import 'dart:async' show Completer, unawaited;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show SynchronousFuture, ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page_gap.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_side_buttons.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:octo_image/octo_image.dart' show OctoImage;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'guarded_picture_fixtures.dart';
import 'recorded_trackpad_streams.dart';

const Size _window = Size(400, 800);
final ValueNotifier<double> _noPixelRatio = ValueNotifier(1);
const double _third = 400 / 3;

/// One thumbnail's place: the strip's scroll offset per item.
final double _slot = math.max(42 + 2, TapTargetSize.currentMinimum.width);
const Offset _windowCenter = Offset(200, 400);
const Duration _frame = Duration(milliseconds: 16);
const Duration _fade = Duration(milliseconds: 200);
const TargetPlatformVariant _bothPlatforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

/// A picture that stays in flight until [open], then loads a clone of [image]
/// for every caller.
class GatedPicture extends ImageProvider<GatedPicture> {
  new(this.image);

  final ui.Image image;
  final Completer<void> _gate = Completer<void>();

  void open() => _gate.complete();

  @override
  Future<GatedPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<GatedPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    GatedPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    _gate.future.then((_) => ImageInfo(image: image.clone())),
  );
}

/// A trackpad flick's wheel deltas along x: a ramp up, a decay, and a long
/// tail of 1 px events, 16 ms apart, 40 events in all.
final List<double> _flickWithTail = [
  4, 10, 18, 26, 30, 30, 26, 22, 18, 14, 11, 8, 6, 4, 3, 2, //
  for (var i = 0; i < 24; i++) 1,
];

/// The wheel deltas of a second flick that starts from a standstill.
const List<double> _fastFlick = [4, 12, 30, 26, 20, 14, 10, 7, 5, 3, 2, 1, 1];

/// A hard flick, peak 60, whose tail decays to 1 px.
final List<double> _hardFlickWithTail = [
  8, 20, 40, 60, 55, 45, 35, 25, 18, 12, 8, 5, 3, 2, //
  for (var i = 0; i < 15; i++) 1,
];

/// A gentle flick that starts from the standstill of a decayed tail.
const List<double> _gentleFlick = [2, 5, 9, 12, 10, 7, 4, 2, 1, 1];

/// A slow swipe whose finger-phase deltas jitter, 42 events in all.
final List<double> _jitteryFlick = [
  for (var i = 0; i < 6; i++) ...[6, 9, 5, 12, 7, 10, 6],
];

void main() {
  late List<ReadyPicture> pictures;

  Future<ui.Image> decodedImage(
    WidgetTester tester,
    int width,
    int height,
  ) async => (await tester.runAsync(
    () => createTestImage(width: width, height: height, cache: false),
  ))!;

  Future<void> makePictures(WidgetTester tester) async {
    final made = <ReadyPicture>[];
    await tester.runAsync(() async {
      for (var i = 0; i < 4; i++) {
        made.add(ReadyPicture(await createTestImage(width: 64, height: 48)));
      }
    });
    pictures = made;
  }

  Future<MediaViewerState> pumpViewer(
    WidgetTester tester, {
    int count = 4,
    int initialIndex = 0,
    TextDirection direction = TextDirection.ltr,
    bool reduceMotion = false,
    StratumHighContrastMode highContrast = StratumHighContrastMode.system,
    List<MediaViewerItem> Function()? items,
    ValueListenable<double>? pixelRatio,
    Size window = _window,
    double scale = 1,
    bool settles = true,
    StratumThemeSet? themes,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await makePictures(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en')],
        builder: (context, child) => Directionality(
          textDirection: direction,
          child: ValueListenableBuilder<double>(
            valueListenable: pixelRatio ?? _noPixelRatio,
            builder: (context, ratio, _) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: reduceMotion,
                devicePixelRatio: pixelRatio == null ? null : ratio,
              ),
              child: StratumThemeApplication(
                themes: themes ?? defaultThemeSet,
                themeMode: ThemeMode.dark,
                highContrast: highContrast,
                child: Transform.scale(scale: scale, child: child),
              ),
            ),
          ),
        ),
        home: MediaViewer(
          items: items != null
              ? items()
              : [
                  for (var i = 0; i < count; i++)
                    MediaViewerItem.image(pictures[i]),
                ],
          initialIndex: initialIndex,
        ),
      ),
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      // The spinner of a picture on its way never settles.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    return tester.state<MediaViewerState>(find.byType(MediaViewer));
  }

  Finder pictureOf(int index) => find.descendant(
    of: find.byType(MediaViewerPage),
    matching: find.byWidgetPredicate(
      (widget) => widget is Image && sourceOf(widget.image) == pictures[index],
    ),
  );

  List<int> drawnWidths(WidgetTester tester, Finder within) => [
    for (final raw in tester.widgetList<RawImage>(
      find.descendant(of: within, matching: find.byType(RawImage)),
    ))
      if (raw.image != null) raw.image!.width,
  ];

  late GatedPicture gated;

  Future<List<MediaViewerItem> Function()> slowFirst(
    WidgetTester tester, {
    bool withPreview = true,
  }) async {
    final preview = ReadyPicture(await decodedImage(tester, 8, 4));
    gated = GatedPicture(await decodedImage(tester, 16, 12));
    return () => [
      MediaViewerItem.image(gated, preview: withPreview ? preview : null),
      MediaViewerItem.image(pictures[1]),
    ];
  }

  Finder sideButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  Finder thumbnail(int index) => find
      .descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumInkWell),
      )
      .at(index);

  Finder labeledThumbnail(int index, int count) => find.descendant(
    of: find.byType(MediaViewerStrip),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is StratumInkWell &&
          widget.semantics?.label == 'Image ${index + 1} of $count',
    ),
  );

  Finder cropOf(Finder thumb) =>
      find.descendant(of: thumb, matching: find.byType(ClipRRect)).first;

  Size cropSize(WidgetTester tester, Finder thumb) =>
      tester.getSize(cropOf(thumb));

  Rect cropRect(WidgetTester tester, Finder thumb) =>
      tester.getRect(cropOf(thumb));

  double stripPixels(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(Scrollable),
        ),
      )
      .position
      .pixels;

  List<MediaViewerItem> twenty() => [
    for (var i = 0; i < 20; i++) MediaViewerItem.image(pictures[i % 4]),
  ];

  PageController pagerOf(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!;

  bool holdingPage(WidgetTester tester) =>
      (pagerOf(tester) as MediaViewerPagerController).isHoldingPage;

  Future<void> swipe(WidgetTester tester, double dx, {double speed = 100}) =>
      tester.fling(find.byType(PageView), Offset(dx, 0), speed);

  group('probe: a jump under locked physics', () {
    testWidgets('moves the pager and leaves it parked between pages', (
      tester,
    ) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageView(
            controller: controller,
            physics: const NeverScrollableScrollPhysics(),
            pageSnapping: false,
            children: const [SizedBox(), SizedBox(), SizedBox()],
          ),
        ),
      );

      controller.position.jumpTo(120);
      await tester.pumpAndSettle();

      expect(controller.position.pixels, 120);
      expect(controller.page, closeTo(0.3, 1e-6));
    });
  });

  group('swipe to the next item', () {
    testWidgets('a drag past a third of the width moves to the next item', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await swipe(tester, -(_third + 20));
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(pictureOf(1), findsOneWidget);
      expect(tester.getRect(pictureOf(1)).center.dx, 200);
    });

    testWidgets('a fling faster than 650 logical px per second moves on '
        'though short', (tester) async {
      final viewer = await pumpViewer(tester);

      await swipe(tester, -60, speed: 1200);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
    });

    testWidgets('the item in view changes once the swipe settles, and the '
        'arriving picture stays mounted', (tester) async {
      final viewer = await pumpViewer(tester);
      Finder arriving() => find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is MediaViewerPage && widget.position == 2,
        ),
        matching: find.byType(CoverPicture),
      );

      final drag = await tester.startGesture(const Offset(300, 400));
      for (var i = 0; i < 16; i++) {
        await drag.moveBy(const Offset(-16, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(pagerOf(tester).page, greaterThan(0.5));
      expect(viewer.index, 0);
      final picture = tester.state(arriving());

      await drag.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(tester.state(arriving()), same(picture));
    });

    testWidgets('a shorter and slower drag settles back', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);

      await swipe(tester, _third - 30, speed: 200);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(tester.getRect(pictureOf(1)).center.dx, 200);
    });

    testWidgets('under right-to-left text the next item lies to the left', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, direction: TextDirection.rtl);

      final gesture = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final current = tester.getRect(pictureOf(0)).center.dx;
      final next = tester.getRect(pictureOf(1)).center.dx;
      expect(next, lessThan(current));

      await gesture.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(viewer.index, 1);
    });

    testWidgets('a zoomed item takes the drag as a pan and the pager stays', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      final before = viewer.zoom.transformation.value.getTranslation().x;

      await tester.drag(find.byType(PageView), const Offset(-60, 0));
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(
        viewer.zoom.transformation.value.getTranslation().x,
        lessThan(before),
      );
      expect(pagerOf(tester).page, 0);
    });
  });

  group('drag with a mouse or a long first move', () {
    Future<void> dragLeft(
      WidgetTester tester, {
      PointerDeviceKind kind = PointerDeviceKind.mouse,
      int buttons = kPrimaryButton,
      double firstMove = 10,
      double total = 200,
      Duration gap = const Duration(milliseconds: 50),
      double step = 10,
    }) async {
      final gesture = await tester.startGesture(
        const Offset(300, 400),
        kind: kind,
        buttons: buttons,
      );
      var moved = firstMove;
      var clock = gap;
      await gesture.moveBy(Offset(-firstMove, 0), timeStamp: clock);
      await tester.pump(gap);
      while (moved < total) {
        clock += gap;
        await gesture.moveBy(Offset(-step, 0), timeStamp: clock);
        await tester.pump(gap);
        moved += step;
      }
      await gesture.up(timeStamp: clock);
      await tester.pumpAndSettle();
    }

    testWidgets('a mouse drag past a third of the width moves to the next '
        'item', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester);

      expect(viewer.index, 1);
      expect(tester.getRect(pictureOf(1)).center.dx, 200);
    });

    testWidgets('a slow touch drag of 60 px at 1280 px wide settles back', (
      tester,
    ) async {
      final viewer = await pumpViewer(
        tester,
        window: const Size(1280, 800),
        initialIndex: 1,
      );

      await dragLeft(
        tester,
        kind: PointerDeviceKind.touch,
        total: 60,
        gap: const Duration(milliseconds: 100),
      );

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a handed-off drag moves the page by the whole travel of the '
        'finger', (tester) async {
      await pumpViewer(tester);

      final gesture = await tester.startGesture(const Offset(300, 400));
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(milliseconds: 50));

      expect(pagerOf(tester).position.pixels, closeTo(40, 0.01));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a shorter and slower mouse drag settles back', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester, total: _third - 30);

      expect(viewer.index, 0);
      expect(tester.getRect(pictureOf(0)).center.dx, 200);
    });

    testWidgets('a mouse flick faster than 650 logical px per second moves on '
        'though short', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(
        tester,
        firstMove: 10,
        total: 60,
        gap: const Duration(milliseconds: 8),
      );

      expect(viewer.index, 1);
    });

    testWidgets('a touch drag whose first move is long moves to the next '
        'item', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester, kind: PointerDeviceKind.touch, firstMove: 40);

      expect(viewer.index, 1);
    });

    testWidgets('a mouse drag whose first move is long moves to the next '
        'item', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester, firstMove: 40);

      expect(viewer.index, 1);
    });

    testWidgets('under right-to-left text a mouse drag to the right moves to '
        'the next item', (tester) async {
      final viewer = await pumpViewer(tester, direction: TextDirection.rtl);

      final gesture = await tester.startGesture(
        const Offset(100, 400),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(pagerOf(tester).page, greaterThan(0));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(tester.getRect(pictureOf(1)).center.dx, 200);
    });

    testWidgets('a zoomed item takes a mouse drag as a pan and the pager '
        'stays', (tester) async {
      final viewer = await pumpViewer(tester);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      final before = viewer.zoom.transformation.value.getTranslation().x;

      await dragLeft(tester, total: 60);

      expect(viewer.index, 0);
      expect(
        viewer.zoom.transformation.value.getTranslation().x,
        lessThan(before),
      );
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a drag with the secondary mouse button changes nothing', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester, buttons: kSecondaryButton);

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a press that holds the primary button with another still '
        'moves to the next item', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester, buttons: kPrimaryButton | kSecondaryButton);

      expect(viewer.index, 1);
    });

    testWidgets('a stylus drag moves to the next item', (tester) async {
      final viewer = await pumpViewer(tester);

      await dragLeft(tester, kind: PointerDeviceKind.stylus);

      expect(viewer.index, 1);
    });

    testWidgets('a mostly vertical mouse drag never moves the page', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      final gesture = await tester.startGesture(
        const Offset(300, 400),
        kind: PointerDeviceKind.mouse,
        buttons: kPrimaryButton,
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(-3, -20));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(pagerOf(tester).page, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a pointer cancelled in the middle of a drag settles the page '
        'back', (tester) async {
      final viewer = await pumpViewer(tester);

      final gesture = await tester.startGesture(
        const Offset(300, 400),
        kind: PointerDeviceKind.mouse,
        buttons: kPrimaryButton,
      );
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(pagerOf(tester).page, greaterThan(0));
      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
      expect(holdingPage(tester), isFalse);
    });

    testWidgets('a second finger landing in the middle of a drag zooms and '
        'settles the page by the release rule', (tester) async {
      final viewer = await pumpViewer(tester);

      final first = await tester.startGesture(
        const Offset(300, 400),
        pointer: 1,
      );
      await first.moveBy(const Offset(-40, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await first.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 50));
      expect(pagerOf(tester).page, greaterThan(0));
      final second = await tester.startGesture(
        const Offset(100, 400),
        pointer: 2,
      );
      await first.moveTo(const Offset(330, 400));
      await second.moveTo(const Offset(30, 400));
      await tester.pump();
      expect(viewer.zoom.scale, greaterThan(1));
      await first.up();
      await second.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a viewer closed in the middle of a drag raises no error', (
      tester,
    ) async {
      await pumpViewer(tester);
      final gesture = await tester.startGesture(const Offset(300, 400));
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 50));
      expect(holdingPage(tester), isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
    });

    testWidgets('an arrow key in the middle of a drag moves to the next item '
        'and leaves the pager free', (tester) async {
      final viewer = await pumpViewer(tester);

      final gesture = await tester.startGesture(
        const Offset(300, 400),
        pointer: 1,
      );
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 50));
      expect(holdingPage(tester), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
      expect(holdingPage(tester), isFalse);

      await swipe(tester, -300);
      await tester.pumpAndSettle();

      expect(viewer.index, 2);
    });

    testWidgets('a strip scrub by a second finger in the middle of a drag '
        'ends the drag and leaves the pager free', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);

      final first = await tester.startGesture(
        const Offset(300, 400),
        pointer: 1,
      );
      await first.moveBy(const Offset(-40, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await first.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 50));
      expect(holdingPage(tester), isTrue);
      final second = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
        pointer: 2,
      );
      await second.moveBy(const Offset(-kTouchSlop - 2, 0));
      await second.moveBy(const Offset(-80, 0));
      await tester.pump(_frame);

      expect(viewer.index, 10);
      expect(holdingPage(tester), isFalse);
      await second.up();
      await first.up();
      await tester.pumpAndSettle();
      expect(pagerOf(tester).page, 10);

      await swipe(tester, -300);
      await tester.pumpAndSettle();

      expect(viewer.index, 11);
    });
  });

  group('page by the wheel', () {
    var clock = Duration.zero;

    setUp(() => clock = Duration.zero);

    /// Sends [events] wheel events of [delta] a frame apart, calling
    /// [onFrame] after each frame.
    Future<void> burst(
      WidgetTester tester,
      Offset delta, {
      int events = 6,
      Offset at = _windowCenter,
      VoidCallback? onFrame,
    }) async {
      for (var i = 0; i < events; i++) {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: clock,
            position: at,
            scrollDelta: delta,
          ),
        );
        await tester.pump(_frame);
        clock += _frame;
        onFrame?.call();
      }
    }

    /// Sends a mouse wheel event of each of [deltas], a frame apart, calling
    /// [onFrame] after each frame.
    Future<void> wheelEvents(
      WidgetTester tester,
      List<Offset> deltas, {
      VoidCallback? onFrame,
    }) async {
      for (final delta in deltas) {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: clock,
            position: _windowCenter,
            scrollDelta: delta,
          ),
        );
        await tester.pump(_frame);
        clock += _frame;
        onFrame?.call();
      }
    }

    /// Sends one flick as a browser that reports a trackpad as a mouse does:
    /// a wheel event of each of [deltas] along x, a frame apart.
    Future<void> flick(WidgetTester tester, List<double> deltas) =>
        wheelEvents(tester, [for (final delta in deltas) Offset(delta, 0)]);

    /// Runs the frames of a move to its end, calling [onFrame] after each,
    /// then lets the burst's idle gap pass.
    Future<void> settle(WidgetTester tester, {VoidCallback? onFrame}) async {
      for (var i = 0; i < 100 && tester.binding.hasScheduledFrame; i++) {
        await tester.pump(_frame);
        clock += _frame;
        onFrame?.call();
      }
      await tester.pumpAndSettle();
      clock += const Duration(milliseconds: 500);
    }

    testWidgets('a wheel burst at 1× moves exactly one page, the index '
        'changes once, and no frame shows an in-between pixel offset before '
        'the move starts', (tester) async {
      final viewer = await pumpViewer(tester);
      final pager = pagerOf(tester);
      final indexes = <int>[];
      final pages = <double>[];
      void sample() {
        indexes.add(viewer.index);
        pages.add(pager.page!);
      }

      await burst(tester, const Offset(60, 0), onFrame: sample);
      await settle(tester, onFrame: sample);

      expect(pages.first, 0);
      expect(pages.last, closeTo(1, 1e-9));
      for (var i = 1; i < pages.length; i++) {
        expect(pages[i], greaterThanOrEqualTo(pages[i - 1]));
      }
      final changes = [
        for (var i = 1; i < indexes.length; i++)
          if (indexes[i] != indexes[i - 1]) i,
      ];
      expect(changes, hasLength(1));
      expect(indexes.last, 1);
      expect(pages[changes.single], closeTo(1, 1e-9));
    });

    testWidgets('two bursts apart move two pages', (tester) async {
      final viewer = await pumpViewer(tester);

      await burst(tester, const Offset(60, 0));
      await settle(tester);
      expect(viewer.index, 1);

      await burst(tester, const Offset(60, 0));
      await settle(tester);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('two touch swipes in a row each land one page on', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await swipe(tester, -(_third + 20));
      await tester.pumpAndSettle();
      expect(viewer.index, 1);

      await swipe(tester, -(_third + 20));
      await tester.pumpAndSettle();

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('a vertical wheel burst with no key held pages', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await burst(tester, const Offset(0, 40));
      await settle(tester);
      expect(viewer.index, 1);

      await burst(tester, const Offset(0, -40));
      await settle(tester);

      expect(viewer.index, 0);
    });

    testWidgets('under right-to-left text a horizontal burst pages the way '
        'the pages lie', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 1,
        direction: TextDirection.rtl,
      );

      await burst(tester, const Offset(-60, 0));
      await settle(tester);
      expect(viewer.index, 2);

      await burst(tester, const Offset(60, 0));
      await settle(tester);

      expect(viewer.index, 1);
    });

    testWidgets('a burst on the last item moves nothing', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 3);

      await burst(tester, const Offset(0, 40));
      await settle(tester);

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    testWidgets('a burst on the first item moves nothing', (tester) async {
      final viewer = await pumpViewer(tester);

      await burst(tester, const Offset(0, -40));
      await settle(tester);

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a burst moves no page until its travel passes 50 logical '
        'px, then moves one page', (tester) async {
      final viewer = await pumpViewer(tester);
      final pager = pagerOf(tester) as MediaViewerPagerController;

      await burst(tester, const Offset(12, 0), events: 4);
      await settle(tester);
      expect(viewer.index, 0);
      expect(pager.page, 0);

      final moving = <int?>[];
      await burst(
        tester,
        const Offset(12, 0),
        events: 5,
        onFrame: () => moving.add(pager.movingTo),
      );
      await settle(tester);

      expect(moving, [null, null, null, null, 1]);
      expect(viewer.index, 1);
    });

    testWidgets('a burst whose first event leans the other way pages the way '
        'it travels', (tester) async {
      final deltas = [
        const Offset(0.5, -1),
        for (var i = 0; i < 20; i++) const Offset(4, 0),
      ];
      final viewer = await pumpViewer(tester, initialIndex: 1);

      await wheelEvents(tester, deltas);
      await settle(tester);
      expect(viewer.index, 2);

      viewer.showItem(0);
      await tester.pumpAndSettle();
      await wheelEvents(tester, deltas);
      await settle(tester);

      expect(viewer.index, 1);
    });

    testWidgets('a burst at the first item that moves no page leaves its '
        'travel the other way free to page', (tester) async {
      final viewer = await pumpViewer(tester);

      await wheelEvents(tester, [
        for (var i = 0; i < 2; i++) const Offset(-30, 0),
        for (var i = 0; i < 2; i++) const Offset(30, 0),
      ]);
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a burst that outlasts the move steps once', (tester) async {
      final viewer = await pumpViewer(tester);

      await burst(tester, const Offset(30, 0), events: 40);
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('one flick with a decaying tail moves one page', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await flick(tester, _flickWithTail);
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('two flicks half a second apart, the second rising inside the '
        "first one's tail, move two pages", (tester) async {
      final viewer = await pumpViewer(tester);

      await flick(tester, _flickWithTail.sublist(0, 31));
      await flick(tester, _fastFlick);
      await settle(tester);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('a gentle flick inside the decayed tail of a hard flick moves '
        'a second page', (tester) async {
      final viewer = await pumpViewer(tester);

      await flick(tester, _hardFlickWithTail);
      await flick(tester, _gentleFlick);
      await settle(tester);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('one jittery slow swipe that outlasts the move moves one '
        'page', (tester) async {
      final viewer = await pumpViewer(tester);

      await flick(tester, _jitteryFlick);
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a coalesced spike inside a momentum tail moves no further '
        'page', (tester) async {
      final viewer = await pumpViewer(tester);

      await flick(tester, [
        ..._flickWithTail.sublist(0, 24),
        8,
        18,
        6,
        4,
        3,
        2,
        1,
        1,
        1,
      ]);
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a Ctrl wheel zoom-out that reaches 1× and goes on with Ctrl '
        'released pages nothing', (tester) async {
      final viewer = await pumpViewer(tester);
      viewer.zoom
        ..zoomIn()
        ..zoomIn();
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await burst(tester, const Offset(0, 400), events: 1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      expect(viewer.zoom.scale, 1);
      await burst(tester, const Offset(0, 400), events: 4);
      await settle(tester);

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a horizontal trackpad scroll with Ctrl held at 1× leaves the '
        'page where it is', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 2);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      for (var i = 0; i < 6; i++) {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: clock,
            kind: PointerDeviceKind.trackpad,
            position: _windowCenter,
            scrollDelta: const Offset(60, 0),
          ),
        );
        await tester.pump(_frame);
        clock += _frame;
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await settle(tester);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('a wheel burst over a zoomed item pans and never pages', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);
      viewer.zoom
        ..zoomIn()
        ..zoomIn();
      await tester.pumpAndSettle();
      final before = viewer.zoom.transformation.value.getTranslation().x;

      await burst(tester, const Offset(30, 0));
      await settle(tester);

      expect(
        viewer.zoom.transformation.value.getTranslation().x,
        lessThan(before),
      );
      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a wheel over a long caption scrolls the caption and the '
        'page stays', (tester) async {
      final viewer = await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(pictures[0], caption: 'A long caption. ' * 400),
          for (var i = 1; i < 4; i++) MediaViewerItem.image(pictures[i]),
        ],
      );
      final caption = find.descendant(
        of: find.byType(MediaViewerCaption),
        matching: find.byType(Scrollable),
      );
      final scroll = tester.state<ScrollableState>(caption);

      await burst(
        tester,
        const Offset(0, 40),
        at: tester.getCenter(find.byType(MediaViewerCaption)),
      );
      await settle(tester);

      expect(scroll.position.pixels, greaterThan(0));
      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    /// Lets the burst's idle gap pass and the strip settle on its thumbnail.
    Future<void> restStrip(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
    }

    testWidgets('a wheel over the strip moves the item under the middle at '
        'once and the strip rests centered on it', (tester) async {
      final viewer = await pumpViewer(
        tester,
        items: () => [
          for (var i = 0; i < 20; i++) MediaViewerItem.image(pictures[i % 4]),
        ],
      );
      final indexes = <int>[viewer.index];

      await burst(
        tester,
        const Offset(60, 0),
        at: tester.getCenter(find.byType(MediaViewerStrip)),
        onFrame: () {
          if (viewer.index != indexes.last) indexes.add(viewer.index);
        },
      );

      expect(viewer.index, 8);
      expect(pagerOf(tester).page, viewer.index);
      expect(indexes, orderedEquals([...indexes]..sort()));
      await settle(tester);
      await restStrip(tester);

      expect(pagerOf(tester).page, viewer.index);
      expect(holdingPage(tester), isFalse);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(200, 1),
      );
      expect(stripPixels(tester), closeTo(viewer.index * _slot, 0.5));
    });

    testWidgets(
      'a vertical wheel over a strip that overflows scrubs the items and the '
      'strip rests centered on one',
      (tester) async {
        final viewer = await pumpViewer(
          tester,
          items: () => [
            for (var i = 0; i < 25; i++) MediaViewerItem.image(pictures[i % 4]),
          ],
        );

        await burst(
          tester,
          const Offset(0, 60),
          at: tester.getCenter(find.byType(MediaViewerStrip)),
        );
        await settle(tester);
        await restStrip(tester);

        expect(viewer.index, 8);
        expect(pagerOf(tester).page, viewer.index);
        expect(
          tester.getCenter(labeledThumbnail(viewer.index, 25)).dx,
          closeTo(200, 1),
        );
      },
    );

    testWidgets('reduced motion: a wheel over the strip rests centered '
        'at once when the burst ends', (tester) async {
      final viewer = await pumpViewer(
        tester,
        reduceMotion: true,
        items: () => [
          for (var i = 0; i < 20; i++) MediaViewerItem.image(pictures[i % 4]),
        ],
      );

      await burst(
        tester,
        const Offset(60, 0),
        at: tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();

      expect(viewer.index, 8);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(200, 1),
      );
    });

    testWidgets('a wheel burst that outlasts the caption room never pages', (
      tester,
    ) async {
      final viewer = await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(pictures[0], caption: 'A long caption. ' * 22),
          for (var i = 1; i < 4; i++) MediaViewerItem.image(pictures[i]),
        ],
      );
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(MediaViewerCaption),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scroll.position.maxScrollExtent, inInclusiveRange(1, 200));

      await burst(
        tester,
        const Offset(0, 60),
        at: tester.getCenter(find.byType(MediaViewerCaption)),
      );
      await settle(tester);

      expect(scroll.position.pixels, scroll.position.maxScrollExtent);
      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    testWidgets('a horizontal wheel burst that outlasts the strip room ends '
        'on the last item, centered', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 12,
        items: () => [
          for (var i = 0; i < 25; i++) MediaViewerItem.image(pictures[i % 4]),
        ],
      );

      await burst(
        tester,
        const Offset(60, 0),
        events: 40,
        at: tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await settle(tester);
      await restStrip(tester);

      expect(viewer.index, 24);
      expect(pagerOf(tester).page, 24);
      expect(tester.getCenter(labeledThumbnail(24, 25)).dx, closeTo(200, 1));
    });

    testWidgets('a wheel over the strip rests when the shared burst gap '
        'passes, not before', (tester) async {
      final viewer = await pumpViewer(
        tester,
        items: () => [
          for (var i = 0; i < 20; i++) MediaViewerItem.image(pictures[i % 4]),
        ],
      );

      await burst(
        tester,
        const Offset(50, 0),
        events: 5,
        at: tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await tester.pump(
        mediaViewerWheelBurstGap - const Duration(milliseconds: 60),
      );
      final before = stripPixels(tester);
      expect((before - viewer.index * _slot).abs(), greaterThan(0.5));

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(stripPixels(tester), closeTo(viewer.index * _slot, 0.5));
    });

    testWidgets('a wheel that lands while a released strip drag still settles '
        'takes the thumbnail it reaches, not the one the drag chose', (
      tester,
    ) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: () => [
          for (var i = 0; i < 25; i++) MediaViewerItem.image(pictures[i % 4]),
        ],
      );
      final strip = tester.getCenter(find.byType(MediaViewerStrip));

      final gesture = await tester.startGesture(strip);
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(Offset(-4.4 * _slot, 0));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pump(_frame);
      await burst(tester, Offset(_slot, 0), events: 5, at: strip);
      await settle(tester);
      await restStrip(tester);

      expect(viewer.index, 17);
      expect(pagerOf(tester).page, viewer.index);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 25)).dx,
        closeTo(200, 1),
      );
    });

    testWidgets('a horizontal wheel over a strip that fits scrubs it to the '
        'last item and the pager only jumps', (tester) async {
      final viewer = await pumpViewer(tester);
      final pages = <double>[];

      await burst(
        tester,
        const Offset(60, 0),
        events: 3,
        at: tester.getCenter(find.byType(MediaViewerStrip)),
        onFrame: () => pages.add(pagerOf(tester).page!),
      );
      await settle(tester, onFrame: () => pages.add(pagerOf(tester).page!));
      await restStrip(tester);

      expect(viewer.index, 3);
      expect(pages.every((page) => page == page.roundToDouble()), isTrue);
      expect(holdingPage(tester), isFalse);
      expect(pagerOf(tester).page, viewer.index);
      expect(tester.getCenter(thumbnail(viewer.index)).dx, closeTo(200, 1));
    });

    testWidgets('a vertical wheel over a strip that fits pages once', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await burst(
        tester,
        const Offset(0, 60),
        at: tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a vertical wheel over a caption that does not overflow pages '
        'once', (tester) async {
      final viewer = await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(pictures[0], caption: 'A short caption.'),
          for (var i = 1; i < 4; i++) MediaViewerItem.image(pictures[i]),
        ],
      );

      await burst(
        tester,
        const Offset(0, 60),
        at: tester.getCenter(find.byType(MediaViewerCaption)),
      );
      await settle(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a thumbnail tap during a wheel burst lands on that item and '
        'frees the pager', (tester) async {
      final viewer = await pumpViewer(tester);

      await burst(tester, const Offset(60, 0), events: 2);
      await tester.tap(thumbnail(3));
      await burst(tester, const Offset(60, 0), events: 4);
      await settle(tester);

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
      expect(holdingPage(tester), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a wheel burst during a strip drag leaves the item in view '
        'and the pager in step after the release', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      await burst(tester, const Offset(60, 0), at: _windowCenter);
      await gesture.up();
      await settle(tester);

      expect(pagerOf(tester).page, viewer.index);
      expect(holdingPage(tester), isFalse);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(200, 1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the counter and title change only when the pager rests, '
        'while the strip follows the pager each frame', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 10,
        items: () => [
          for (var i = 0; i < 20; i++)
            MediaViewerItem.image(pictures[i % 4], title: 'Title $i'),
        ],
      );
      final pager = pagerOf(tester);
      final start = stripPixels(tester);
      final pages = <double>[];
      final isShowingStart = <bool>[];
      final stripWhileMoving = <double>[];
      void sample() {
        pages.add(pager.page!);
        isShowingStart.add(
          find.text('11 of 20').evaluate().isNotEmpty &&
              find.text('Title 10').evaluate().isNotEmpty,
        );
        if (pager.page! > 10.2 && pager.page! < 10.8) {
          stripWhileMoving.add(stripPixels(tester));
        }
      }

      await burst(tester, const Offset(60, 0), onFrame: sample);
      await settle(tester, onFrame: sample);

      for (var i = 0; i < pages.length; i++) {
        if (pages[i] < 11 - 1e-9) expect(isShowingStart[i], isTrue);
      }
      expect(viewer.index, 11);
      expect(find.text('12 of 20'), findsOneWidget);
      expect(find.text('Title 11'), findsOneWidget);
      expect(
        stripWhileMoving.any(
          (pixels) => pixels > start && pixels < start + _slot,
        ),
        isTrue,
      );
      expect(stripPixels(tester), closeTo(start + _slot, 0.01));
    });

    testWidgets('a scroll that ends between two pages changes no item until '
        'the pager rests', (tester) async {
      final viewer = await pumpViewer(tester);

      pagerOf(tester).position.jumpTo(240);
      expect(viewer.index, 0);

      await tester.pumpAndSettle();
      expect(viewer.index, 1);
    });
  });

  group('follow a trackpad swipe', () {
    var clock = Duration.zero;

    setUp(() => clock = Duration.zero);

    /// Sends a web trackpad's wheel events, one of each of [deltas] along x a
    /// frame apart, each with [dy] along y, calling [onFrame] after each
    /// frame; a positive delta moves the content toward the next page.
    Future<void> trackpadSwipe(
      WidgetTester tester,
      List<double> deltas, {
      double dy = 0,
      VoidCallback? onFrame,
    }) async {
      for (final delta in deltas) {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: clock,
            kind: PointerDeviceKind.trackpad,
            position: _windowCenter,
            scrollDelta: Offset(delta, dy),
          ),
        );
        await tester.pump(_frame);
        clock += _frame;
        onFrame?.call();
      }
    }

    /// Lifts the fingers: the stream's lift gap passes and the pager settles.
    Future<void> lift(WidgetTester tester) async {
      await tester.pump(mediaViewerTrackpadLiftGap);
      await tester.pumpAndSettle();
      clock += const Duration(seconds: 1);
    }

    /// Sends a native trackpad pan, one of [moves] px along x a frame apart,
    /// calling [onFrame] after each frame; a negative move pans the content
    /// toward the next page.
    Future<void> nativePan(
      WidgetTester tester,
      List<double> moves, {
      VoidCallback? onFrame,
    }) async {
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      await gesture.panZoomStart(_windowCenter);
      var pan = 0.0;
      for (var i = 1; i <= moves.length; i++) {
        pan += moves[i - 1];
        await gesture.panZoomUpdate(
          _windowCenter,
          pan: Offset(pan, 0),
          timeStamp: _frame * i,
        );
        await tester.pump(_frame);
        onFrame?.call();
      }
      await gesture.panZoomEnd(timeStamp: _frame * (moves.length + 1));
      await tester.pumpAndSettle();
    }

    testWidgets('a slow swipe moves the page with each delta and, short of '
        '50 px, settles back once the fingers lift', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);
      final shown = <double>[];

      await trackpadSwipe(
        tester,
        List.filled(30, 1.5),
        onFrame: () => shown.add(pager.page!),
      );

      for (var i = 0; i < shown.length; i++) {
        expect(shown[i], closeTo(1 + 1.5 * (i + 1) / 400, 1e-9));
      }
      await lift(tester);
      expect(viewer.index, 1);
      expect(pager.page, 1);
      expect(holdingPage(tester), isFalse);
    });

    testWidgets('a slow swipe past a third settles on the next page once the '
        'fingers lift', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);

      await trackpadSwipe(tester, List.filled(40, 4));
      expect(pager.page, closeTo(1.4, 1e-9));
      expect(viewer.index, 1);

      await lift(tester);
      expect(viewer.index, 2);
      expect(pager.page, 2);
    });

    const wide = Size(1280, 800);

    testWidgets('a slow swipe that travels 60 px pages at any width once the '
        'fingers lift', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await trackpadSwipe(tester, List.filled(15, 4));
      expect(viewer.index, 1);

      await lift(tester);
      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('a slow swipe that travels exactly 50 px pages', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await trackpadSwipe(tester, List.filled(10, 5));
      await lift(tester);

      expect(viewer.index, 2);
    });

    testWidgets('a slow swipe that travels 40 px settles back at any width', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await trackpadSwipe(tester, List.filled(10, 4));
      await lift(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a swipe that travels 52 px but ends moving back settles '
        'back', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await trackpadSwipe(tester, [...List.filled(15, 4), -4, -4]);
      await lift(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a swipe past 50 px whose last event moves only along y still '
        'pages', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await trackpadSwipe(tester, List.filled(15, 4));
      await trackpadSwipe(tester, [0], dy: 2);
      await lift(tester);

      expect(viewer.index, 2);
    });

    testWidgets('a mostly vertical swipe moves no page', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);
      final shown = <double>[];

      await trackpadSwipe(
        tester,
        List.filled(50, 3),
        dy: 25,
        onFrame: () => shown.add(pager.page!),
      );
      await lift(tester);

      expect(shown, everyElement(1));
      expect(viewer.index, 1);
    });

    testWidgets('a mostly horizontal swipe that drifts along y follows its '
        'travel along x', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);

      await trackpadSwipe(tester, List.filled(40, 4), dy: 1.5);
      expect(pager.page, closeTo(1.4, 1e-9));

      await lift(tester);
      expect(viewer.index, 2);
    });

    testWidgets('a still wheel event that opens a swipe leaves its axis to '
        'the first event that moves', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);

      await trackpadSwipe(tester, [0, ...List.filled(40, 4)]);
      expect(pager.page, closeTo(1.4, 1e-9));

      await lift(tester);
      expect(viewer.index, 2);
    });

    testWidgets('under right-to-left text a swipe to the right moves to the '
        'next item', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 1,
        direction: TextDirection.rtl,
      );

      await trackpadSwipe(tester, List.filled(40, -4));
      await lift(tester);

      expect(viewer.index, 2);
    });

    testWidgets('a fast short flick moves to the next item', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);

      await trackpadSwipe(tester, [10, 20, 30]);
      expect(pager.page! - 1, lessThan(1 / 3));

      await lift(tester);
      expect(viewer.index, 2);
    });

    /// Lets [duration] pass with no event, as fingers lifted off the pad.
    Future<void> pause(WidgetTester tester, Duration duration) async {
      await tester.pump(duration);
      clock += duration;
    }

    /// A momentum tail whose deltas keep decaying, 16 events in all.
    const decayingTail = [
      3.8, 3.4, 3.0, 2.7, 2.4, 2.1, 1.9, 1.7, //
      1.5, 1.3, 1.2, 1.1, 1.0, 0.9, 0.8, 0.7,
    ];

    /// Expects each page in [shown] after the first [skip] to sit [step] px
    /// further along than the one before.
    void expectFollows(List<double> shown, double step, {int skip = 0}) {
      for (var i = skip + 1; i < shown.length; i++) {
        expect(shown[i] - shown[i - 1], closeTo(step / 400, 1e-9));
      }
    }

    for (final (name, tail, isDetected) in const [
      ('decays', decayingTail, true),
      (
        'repeats a delta as it falls',
        [
          3.8, 3.4, 3.4, 3.0, 2.6, 2.6, 2.2, 1.9, 1.9, //
          1.6, 1.3, 1.3, 1.1, 1.0, 1.0, 1.0, 0.8,
        ],
        true,
      ),
      (
        'jitters up by 1 px as it falls',
        [
          3.8, 3.4, 4.4, 3.0, 2.6, 3.6, 2.2, 1.9, //
          1.6, 2.6, 1.3, 1.1, 1.0, 2.0, 0.8, 0.7,
        ],
        false,
      ),
    ]) {
      testWidgets('a short swipe whose momentum tail $name with no gap '
          'settles back and moves no page once detected', (tester) async {
        final viewer = await pumpViewer(tester, initialIndex: 1);
        final pager = pagerOf(tester) as MediaViewerPagerController;
        final released = <double>[];

        await trackpadSwipe(
          tester,
          [...List.filled(2, 3), ...tail],
          onFrame: () {
            if (pager.movingTo != null) released.add(pager.page!);
          },
        );
        if (isDetected) {
          expect(released, isNotEmpty);
          for (var i = 1; i < released.length; i++) {
            expect(released[i], lessThanOrEqualTo(released[i - 1]));
          }
        }
        await lift(tester);

        expect(viewer.index, 1);
        expect(pager.page, 1);
      });
    }

    for (final (step, landing) in const [(1.2, 2), (4.0, 3)]) {
      testWidgets('a second swipe of $step px a frame 170 ms after the first '
          'follows the fingers from its first event and pages on from where '
          'the first was heading', (tester) async {
        final viewer = await pumpViewer(tester, initialIndex: 1);
        final pager = pagerOf(tester);
        await trackpadSwipe(tester, List.filled(40, 4));
        await pause(tester, const Duration(milliseconds: 170));
        final shown = <double>[pager.page!];

        await trackpadSwipe(
          tester,
          List.filled(40, step),
          onFrame: () => shown.add(pager.page!),
        );

        expectFollows(shown, step);
        await lift(tester);
        expect(viewer.index, landing);
      });
    }

    testWidgets('a swipe back while a swipe settles on the next page returns '
        'to the page before it', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await trackpadSwipe(tester, List.filled(40, 4));
      await pause(tester, const Duration(milliseconds: 170));

      await trackpadSwipe(tester, List.filled(40, -4));
      await lift(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a short slow swipe that interrupts a settle late settles on '
        'the page the settle was heading to', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);
      await trackpadSwipe(tester, List.filled(40, 4));
      await pause(tester, mediaViewerTrackpadLiftGap);
      await pause(tester, _frame);
      await pause(tester, _frame);
      expect(pager.page, greaterThan(1.5));

      await trackpadSwipe(tester, List.filled(10, 1));
      await lift(tester);

      expect(viewer.index, 2);
      expect(pager.page, 2);
    });

    testWidgets('a steady slow swipe right after a decaying tail follows the '
        'fingers from its first event', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);
      await trackpadSwipe(tester, List.filled(11, 4));
      await pause(tester, const Duration(milliseconds: 170));
      await trackpadSwipe(tester, decayingTail);
      final shown = <double>[pager.page!];

      await trackpadSwipe(
        tester,
        List.filled(30, 1.5),
        onFrame: () => shown.add(pager.page!),
      );

      expectFollows(shown, 1.5);
      expect(shown.last - shown.first, closeTo(30 * 1.5 / 400, 1e-6));
      await lift(tester);
      expect(viewer.index, 1);
    });

    testWidgets('a momentum event stamped inside the lift gap but heard after '
        'it moves no further page', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await trackpadSwipe(tester, [10, 30, 60, 60, 60, 60]);
      await tester.pump(mediaViewerTrackpadLiftGap);

      await trackpadSwipe(tester, [
        for (var i = 0; i < 14; i++) 55 * math.pow(0.92, i).toDouble(),
      ]);
      await lift(tester);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    /// Sends a recorded browser [stream] at its own timing, calling
    /// [onEvent] after each event.
    Future<void> replay(
      WidgetTester tester,
      RecordedWheelStream stream, {
      VoidCallback? onEvent,
    }) async {
      final start = clock;
      var sent = Duration.zero;
      for (var i = 0; i < stream.deltas.length; i++) {
        final at = Duration(
          microseconds: (stream.timeStamps[i] * 1000).round(),
        );
        await tester.pump(at - sent);
        sent = at;
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: start + at,
            kind: PointerDeviceKind.trackpad,
            position: _windowCenter,
            scrollDelta: Offset(stream.deltas[i], stream.crossDeltaAt(i)),
          ),
        );
        onEvent?.call();
      }
      await tester.pump(_frame);
      clock = start + sent + _frame;
    }

    for (final (name, stream) in const [
      ('swipe', recordedSwipeLeft),
      ('fast swipe', recordedFastSwipeLeft),
    ]) {
      testWidgets('a recorded flick ($name) moves exactly one page and '
          'settles while its momentum still runs', (tester) async {
        final viewer = await pumpViewer(tester, initialIndex: 1);
        final pager = pagerOf(tester);
        final shown = <double>[];

        await replay(tester, stream, onEvent: () => shown.add(pager.page!));

        expect(viewer.index, 2);
        expect(pager.page, 2);
        expect(holdingPage(tester), isFalse);
        await lift(tester);
        expect(shown, everyElement(lessThanOrEqualTo(2)));
        expect(viewer.index, 2);
        expect(pager.page, 2);
      });
    }

    testWidgets('a recorded double swipe, the second inside the first '
        "one's momentum, moves two pages", (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 3);

      await replay(tester, recordedDoubleSwipeRight);
      await lift(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a recorded slow drag follows every event up to one page and '
        'settles only once the fingers lift', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 3);
      final pager = pagerOf(tester);
      final shown = <double>[];
      final indexes = <int>{};

      await replay(
        tester,
        recordedSlowDragRight,
        onEvent: () {
          shown.add(pager.page!);
          indexes.add(viewer.index);
        },
      );

      var travel = 0.0;
      for (var i = 0; i < shown.length; i++) {
        travel += recordedSlowDragRight.deltas[i];
        expect(shown[i], closeTo(math.max(2, 3 + travel / 400), 1e-9));
      }
      expect(indexes, {3});
      await lift(tester);
      expect(viewer.index, 2);
    });

    for (final (n, swipe) in recordedSlowSwipes.indexed) {
      testWidgets('a recorded slow swipe (${n + 1}) follows every event, '
          'releases only at the lift, and pages at 1280 px wide', (
        tester,
      ) async {
        final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);
        final pager = pagerOf(tester) as MediaViewerPagerController;
        final shown = <double>[];
        final headings = <int?>[];

        await replay(
          tester,
          swipe,
          onEvent: () {
            shown.add(pager.page!);
            headings.add(pager.movingTo);
          },
        );

        var travel = 0.0;
        for (var i = 0; i < shown.length; i++) {
          travel += swipe.deltas[i];
          expect(shown[i], closeTo(1 + travel / 1280, 1e-9));
        }
        expect(headings, everyElement(isNull));
        expect(viewer.index, 1);
        await lift(tester);
        expect(viewer.index, 2);
        expect(pager.page, 2);
      });
    }

    testWidgets('a recorded slow drag 39 ms into a recorded momentum tail is '
        'followed once the stream stops decaying', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      const flick = recordedSwipeLeft;
      final kept = flick.deltas.length - 29;
      const drag = recordedSlowDragRight;
      final dragStart = flick.timeStamps[kept - 1] + 39;

      await replay(
        tester,
        RecordedWheelStream(
          timeStamps: [
            ...flick.timeStamps.take(kept),
            for (final at in drag.timeStamps) dragStart + at,
          ],
          deltas: [
            ...flick.deltas.take(kept),
            for (final delta in drag.deltas) -delta,
          ],
        ),
      );
      await lift(tester);

      expect(viewer.index, 3);
    });

    testWidgets('a flick whose followed momentum outruns a page stops one '
        'page on and settles there', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final pager = pagerOf(tester);
      final shown = <double>[];

      await trackpadSwipe(tester, [
        10,
        30,
        60,
        60,
        60,
        60,
        50,
        40,
        30,
        20,
        10,
        5,
      ], onFrame: () => shown.add(pager.page!));
      await lift(tester);

      expect(shown, everyElement(lessThanOrEqualTo(2)));
      expect(viewer.index, 2);
      expect(pager.page, 2);
    });

    testWidgets('reduced motion: a released swipe jumps to its page', (
      tester,
    ) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 1,
        reduceMotion: true,
      );

      await trackpadSwipe(tester, List.filled(40, 4));
      await tester.pump(mediaViewerTrackpadLiftGap);
      await tester.pump();

      expect(pagerOf(tester).page, 2);
      expect(viewer.index, 2);
    });

    MediaViewerItem fileItem(String name) => MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List.fromList([1, 2, 3]), name: name),
    );

    /// Two pictures, then a card that cannot preview, then two pictures.
    List<MediaViewerItem> withCard() => [
      MediaViewerItem.image(pictures[0]),
      MediaViewerItem.image(pictures[1]),
      fileItem('logo.svg'),
      MediaViewerItem.image(pictures[2]),
      MediaViewerItem.image(pictures[3]),
    ];

    testWidgets('a swipe that starts on a cannot-preview card moves to the '
        'next item, and the counter follows', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 2, items: withCard);
      expect(find.text('3 of 5'), findsOneWidget);

      await trackpadSwipe(tester, List.filled(40, 4));
      await lift(tester);

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
      expect(find.text('4 of 5'), findsOneWidget);
    });

    testWidgets('a long swipe on a cannot-preview card moves one page', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 2, items: withCard);
      final pager = pagerOf(tester);
      final shown = <double>[];

      await trackpadSwipe(
        tester,
        List.filled(40, 30),
        onFrame: () => shown.add(pager.page!),
      );
      await lift(tester);

      expect(shown, everyElement(lessThanOrEqualTo(3)));
      expect(viewer.index, 3);
      expect(pager.page, 3);
    });

    testWidgets('a flick from a picture to a cannot-preview card, whose '
        'momentum goes on over the card, stays on the card', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, items: withCard);

      await replay(tester, recordedSwipeLeft);
      await lift(tester);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
      expect(find.text('3 of 5'), findsOneWidget);
    });

    /// Sends a mouse wheel's sideways burst of five notches.
    Future<void> sidewaysWheel(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: _frame * i,
            position: _windowCenter,
            scrollDelta: const Offset(100, 0),
          ),
        );
        await tester.pump(_frame);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('a sideways mouse wheel burst over a cannot-preview card '
        'pages once', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 2, items: withCard);

      await sidewaysWheel(tester);

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    testWidgets('a swipe on a file with no preview moves to the next item', (
      tester,
    ) async {
      final viewer = await pumpViewer(
        tester,
        items: () => [fileItem('song.mp3'), MediaViewerItem.image(pictures[0])],
      );

      await trackpadSwipe(tester, List.filled(40, 4));
      await lift(tester);

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a swipe on a file still loading moves to the next item', (
      tester,
    ) async {
      final viewer = await pumpViewer(
        tester,
        settles: false,
        items: () => [
          MediaViewerItem.file(
            MediaViewerFile.load(
              (_) => Completer<Uint8List>().future,
              name: 'notes.txt',
            ),
          ),
          MediaViewerItem.image(pictures[0]),
        ],
      );

      await trackpadSwipe(tester, List.filled(40, 4));
      await tester.pump(mediaViewerTrackpadLiftGap);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a sideways Ctrl wheel over a cannot-preview card moves '
        'nothing', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 2, items: withCard);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);

      await sidewaysWheel(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('at the first and last item a swipe holds at the edge and '
        'rests there, as a drag does', (tester) async {
      final viewer = await pumpViewer(tester);
      final pager = pagerOf(tester);
      final shown = <double>[];

      await trackpadSwipe(
        tester,
        List.filled(40, -4),
        onFrame: () => shown.add(pager.page!),
      );
      await lift(tester);
      expect(shown, everyElement(0));
      expect(viewer.index, 0);
      expect(holdingPage(tester), isFalse);

      viewer.showItem(3);
      await tester.pumpAndSettle();
      shown.clear();
      await trackpadSwipe(
        tester,
        List.filled(40, 4),
        onFrame: () => shown.add(pager.page!),
      );
      await lift(tester);

      expect(shown, everyElement(3));
      expect(viewer.index, 3);
      expect(holdingPage(tester), isFalse);
    });

    testWidgets('a zoomed item pans on a swipe and the page stays', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);
      viewer.zoom
        ..zoomIn()
        ..zoomIn();
      await tester.pumpAndSettle();
      final before = viewer.zoom.transformation.value.getTranslation().x;

      await trackpadSwipe(tester, List.filled(6, 30));
      await lift(tester);

      expect(
        viewer.zoom.transformation.value.getTranslation().x,
        lessThan(before),
      );
      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
      expect(holdingPage(tester), isFalse);
    });

    testWidgets('a native pan follows the fingers and settles on the next '
        'page', (tester) async {
      final viewer = await pumpViewer(tester);
      final pager = pagerOf(tester);
      final shown = <double>[];

      await nativePan(
        tester,
        List.filled(40, -5),
        onFrame: () => shown.add(pager.page!),
      );

      expect(shown.where((page) => page > 0.1 && page < 0.4), isNotEmpty);
      expect(viewer.index, 1);
      expect(pager.page, 1);
    });

    testWidgets('a short slow native pan settles back', (tester) async {
      final viewer = await pumpViewer(tester);

      await nativePan(tester, List.filled(12, -4));

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    const desktop = TargetPlatformVariant({TargetPlatform.macOS});

    testWidgets('a slow native pan that travels 60 px pages at any width', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await nativePan(tester, List.filled(12, -5));

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    }, variant: desktop);

    testWidgets(
      'a slow native pan that travels 40 px settles back at any width',
      (tester) async {
        final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

        await nativePan(tester, List.filled(10, -4));

        expect(viewer.index, 1);
        expect(pagerOf(tester).page, 1);
      },
      variant: desktop,
    );

    testWidgets(
      'a native pan that travels 60 px but ends moving back settles back',
      (tester) async {
        final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

        await nativePan(tester, [...List.filled(16, -4), 2, 2]);

        expect(viewer.index, 1);
        expect(pagerOf(tester).page, 1);
      },
      variant: desktop,
    );

    testWidgets('a fast short native flick pages', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);

      await nativePan(tester, List.filled(3, -15));

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    }, variant: desktop);

    testWidgets('a slow 60 px touch drag after a paging native pan still '
        'settles back on a wide viewer', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);
      await nativePan(tester, List.filled(12, -5));
      expect(viewer.index, 2);
      final gesture = await tester.startGesture(const Offset(640, 400));

      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(-5, 0), timeStamp: _frame * i);
        await tester.pump(_frame);
      }
      await gesture.up(timeStamp: _frame * 12);
      await tester.pumpAndSettle();

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    }, variant: desktop);

    for (final (local, index) in [(60, 1), (40, 0)]) {
      testWidgets('on a viewer drawn at half size, a native pan of $local of '
          'its own px ${index == 1 ? 'pages' : 'settles back'}', (
        tester,
      ) async {
        final viewer = await pumpViewer(tester, scale: 0.5);

        await nativePan(tester, List.filled(10, -local / 20));

        expect(viewer.index, index);
        expect(pagerOf(tester).page, index);
      }, variant: desktop);
    }

    testWidgets(
      'a native pan on a zoomed item pans the picture and the page stays',
      (tester) async {
        final viewer = await pumpViewer(tester, initialIndex: 1, window: wide);
        viewer.zoom
          ..zoomIn()
          ..zoomIn();
        await tester.pumpAndSettle();
        final before = viewer.zoom.transformation.value.getTranslation().x;

        await nativePan(tester, List.filled(12, -5));

        expect(
          viewer.zoom.transformation.value.getTranslation().x,
          lessThan(before),
        );
        expect(viewer.index, 1);
        expect(pagerOf(tester).page, 1);
      },
      variant: desktop,
    );
  });

  group('the gap between moving pages', () {
    Future<TestGesture> dragBy(WidgetTester tester, double dx) async {
      final gesture = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(Offset(dx, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      return gesture;
    }

    double centerOf(WidgetTester tester, int index) =>
        tester.getRect(pictureOf(index)).center.dx;

    testWidgets('mid-drag, 16 px of black separate the two pages', (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await dragBy(tester, -10);

      expect(centerOf(tester, 1) - centerOf(tester, 0), closeTo(416, 0.01));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('each page child sits under its own repaint boundary below '
        'the shift', (tester) async {
      await pumpViewer(tester);

      expect(
        find.descendant(
          of: find.descendant(
            of: find.byType(MediaViewerPageGap),
            matching: find.byType(Transform),
          ),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(RepaintBoundary),
          matching: find.byType(MediaViewerPage),
        ),
        findsWidgets,
      );
    });

    testWidgets('a tap mid-move lands on the page where it is painted', (
      tester,
    ) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      const probe = Key('probe');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageView(
            controller: controller,
            children: [
              for (var i = 0; i < 2; i++)
                MediaViewerPageGap(
                  controller: controller,
                  index: i,
                  child: Listener(
                    key: i == 1 ? probe : null,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      );
      controller.jumpTo(200);
      await tester.pump();
      final left = tester.getTopLeft(find.byKey(probe)).dx;

      bool hitsProbe(double x) {
        final root = tester.renderObject(find.byKey(probe));
        return tester
            .hitTestOnBinding(Offset(x, 300))
            .path
            .any((entry) => entry.target == root);
      }

      expect(left, greaterThan(800 - 200));
      expect(hitsProbe(left + 4), isTrue);
      expect(hitsProbe(left - 4), isFalse);
    });

    testWidgets('a page shows unshifted while its controller has no page', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaViewerPageGap(
            controller: PageController(),
            index: 3,
            child: const SizedBox(key: Key('child'), width: 50, height: 50),
          ),
        ),
      );

      expect(tester.getTopLeft(find.byKey(const Key('child'))), Offset.zero);
    });

    testWidgets('at rest only the current page shows', (tester) async {
      await pumpViewer(tester);

      expect(pictureOf(1), findsNothing);
      expect(centerOf(tester, 0), 200);
    });

    testWidgets('under right-to-left text the gap mirrors', (tester) async {
      await pumpViewer(tester, direction: TextDirection.rtl);

      final gesture = await dragBy(tester, 10);

      expect(centerOf(tester, 1) - centerOf(tester, 0), closeTo(-416, 0.01));
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('hand the drag to the pager at a pan bound', () {
    Future<MediaViewerState> pumpZoomedAtLeftBound(
      WidgetTester tester, {
      ValueListenable<double>? pixelRatio,
    }) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 1,
        pixelRatio: pixelRatio,
      );
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      viewer.zoom.panBy(const Offset(1000, 0));
      await tester.pump();
      expect(viewer.zoom.transformation.value.getTranslation().x, 0);
      return viewer;
    }

    testWidgets('a horizontal drag past the bound moves the pager and a long '
        'one pages to the previous item', (tester) async {
      final viewer = await pumpZoomedAtLeftBound(tester);

      final gesture = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(25, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(pagerOf(tester).page, lessThan(1));
      expect(pagerOf(tester).page, greaterThan(0.4));

      await gesture.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
      expect(viewer.zoom.scale, 1);
    });

    testWidgets('a short hand-off settles back to the zoomed item', (
      tester,
    ) async {
      final viewer = await pumpZoomedAtLeftBound(tester);

      final gesture = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 4; i++) {
        await gesture.moveBy(const Offset(20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(pagerOf(tester).page, lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
      expect(viewer.zoom.scale, closeTo(2, 1e-6));
    });

    testWidgets('a pan that reaches the bound hands only the rest over', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      final room = -viewer.zoom.transformation.value.getTranslation().x;

      final gesture = await tester.startGesture(const Offset(100, 400));
      await gesture.moveBy(Offset(room + 40, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 16));

      expect(viewer.zoom.transformation.value.getTranslation().x, 0);
      expect(pagerOf(tester).page, lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(viewer.index, 1);
    });

    testWidgets('a drag back after a nudge returns the pager to rest and then '
        'pans the picture', (tester) async {
      final viewer = await pumpZoomedAtLeftBound(tester);

      final gesture = await tester.startGesture(const Offset(200, 400));
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 16));
      expect(pagerOf(tester).page, lessThan(1));
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(-20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(pagerOf(tester).page, 1);
      expect(viewer.zoom.transformation.value.getTranslation().x, lessThan(0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });

    testWidgets('a viewer closed while the pager settles raises no error', (
      tester,
    ) async {
      await pumpZoomedAtLeftBound(tester);

      final gesture = await tester.startGesture(const Offset(200, 400));
      await gesture.moveBy(const Offset(80, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
    });

    testWidgets('a position swapped mid-settle by a pixel ratio change still '
        'commits the page and frees the pager', (tester) async {
      final ratio = ValueNotifier<double>(1);
      addTearDown(ratio.dispose);
      final viewer = await pumpZoomedAtLeftBound(tester, pixelRatio: ratio);
      final swapped = pagerOf(tester).position;

      final gesture = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(25, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 48));
      expect(holdingPage(tester), isTrue);

      ratio.value = 2;
      await tester.pump();
      expect(pagerOf(tester).position, isNot(same(swapped)));
      await tester.pumpAndSettle();

      expect(holdingPage(tester), isFalse);
      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
    });

    test('a fast flick back after a drag forward settles on the page the '
        'drag started from', () {
      expect(
        MediaViewerPagePhysics.targetPage(
          start: 1,
          from: 1,
          page: 1.5,
          velocity: -900,
          lastPage: 3,
        ),
        1,
      );
      expect(
        MediaViewerPagePhysics.targetPage(
          start: 1,
          from: 1,
          page: 1.1,
          velocity: 900,
          lastPage: 3,
        ),
        2,
      );
    });
  });

  group('settle on the theme page spring', () {
    const frame = Duration(milliseconds: 16);

    Future<void> pumpFrames(WidgetTester tester, int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(frame);
      }
    }

    Future<TestGesture> dragSlowly(
      WidgetTester tester,
      double dx, {
      double step = 4,
    }) async {
      final gesture = await tester.startGesture(const Offset(300, 400));
      final steps = (dx.abs() / step).round();
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(Offset(dx.sign * step, 0));
        await tester.pump(frame);
      }
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(Offset.zero);
        await tester.pump(frame);
      }
      return gesture;
    }

    bool isScrolling(WidgetTester tester) =>
        pagerOf(tester).position.isScrollingNotifier.value;

    testWidgets('a released fling settles on the next page within 350 ms', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);

      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 22);

      expect(pagerOf(tester).page, closeTo(1, 0.01));
      expect(isScrolling(tester), isFalse);
      expect(viewer.index, 1);
    });

    testWidgets('a tap on the page during a settle changes nothing about '
        'where the settle lands', (tester) async {
      final viewer = await pumpViewer(tester);

      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 3);
      await tester.tapAt(_windowCenter);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
      expect(holdingPage(tester), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a drag over its distance limit settles within 350 ms and '
        'never passes its page', (tester) async {
      final viewer = await pumpViewer(tester);
      final gesture = await dragSlowly(tester, -(_third + 36));
      expect(pagerOf(tester).page, lessThan(1));

      await gesture.up();
      var highest = 0.0;
      for (var i = 0; i < 22; i++) {
        await tester.pump(frame);
        highest = math.max(highest, pagerOf(tester).page!);
      }

      expect(highest, lessThanOrEqualTo(1 + 1e-6));
      expect(pagerOf(tester).page, closeTo(1, 0.01));
      expect(isScrolling(tester), isFalse);
      expect(viewer.index, 1);
    });

    testWidgets('a drag under the distance limit returns to its page within '
        '350 ms', (tester) async {
      final viewer = await pumpViewer(tester);
      final gesture = await dragSlowly(tester, -(_third - 32));
      expect(pagerOf(tester).page, greaterThan(0.1));

      await gesture.up();
      await pumpFrames(tester, 22);

      expect(pagerOf(tester).page, closeTo(0, 0.01));
      expect(isScrolling(tester), isFalse);
      expect(viewer.index, 0);
    });

    testWidgets('a zoomed item panned past its bound and released settles on '
        'one page within 350 ms, then the pager unlocks and the item in view '
        'changes once', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      viewer.zoom.panBy(const Offset(1000, 0));
      await tester.pump();
      final pager = pagerOf(tester) as MediaViewerPagerController;
      final changes = <int>[];
      final gesture = await dragSlowly(tester, _third + 40);
      expect(pager.page, lessThan(1));
      expect(pager.isHoldingPage, isTrue);

      await gesture.up();
      var last = viewer.index;
      for (var i = 0; i < 22; i++) {
        await tester.pump(frame);
        if (viewer.index != last) changes.add(last = viewer.index);
      }

      expect(pager.page, closeTo(0, 0.01));
      expect(pager.isHoldingPage, isFalse);
      expect(changes, [0]);
      expect(viewer.zoom.scale, 1);
    });

    testWidgets('two quick flicks in a row each move one page', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 3);
      expect(pagerOf(tester).page, lessThan(1.5));

      await swipe(tester, -60, speed: 1200);
      await tester.pumpAndSettle();

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    /// Flicks a mouse 60 px to the left from [from], 10 px every 8 ms.
    Future<void> mouseFlick(WidgetTester tester, Offset from) async {
      const step = Duration(milliseconds: 8);
      final gesture = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      var clock = Duration.zero;
      for (var i = 0; i < 6; i++) {
        clock += step;
        await gesture.moveBy(const Offset(-10, 0), timeStamp: clock);
        await tester.pump(step);
      }
      await gesture.up(timeStamp: clock);
    }

    testWidgets('a second quick flick that starts on the incoming page moves '
        'one page on from it', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await mouseFlick(tester, const Offset(300, 400));
      await pumpFrames(tester, 5);
      expect(pagerOf(tester).page, inInclusiveRange(1.55, 1.75));
      expect(holdingPage(tester), isTrue);
      expect(tester.getRect(pictureOf(2)).left, lessThan(_windowCenter.dx));

      await mouseFlick(tester, _windowCenter);
      await tester.pumpAndSettle();

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    testWidgets('a tap during the settle of a second quick flick keeps the '
        'page that flick heads to', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 3);
      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 2);
      expect(pagerOf(tester).page, inInclusiveRange(1.5, 2));

      await tester.tapAt(_windowCenter);
      await tester.pumpAndSettle();

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    testWidgets('a tap early in the settle of a short flick keeps the page '
        'the flick heads to', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 1);
      expect(pagerOf(tester).page, lessThan(1 + _third / 400));

      await tester.tapAt(_windowCenter);
      await tester.pumpAndSettle();

      expect(viewer.index, 2);
      expect(pagerOf(tester).page, 2);
    });

    testWidgets('an arrow key during the settle of a flick steps on from the '
        'page the flick heads to', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 3);
      expect(pagerOf(tester).page, lessThan(1.5));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    testWidgets('a drag that interrupts a settle lands on one page', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester);
      await swipe(tester, -60, speed: 1200);
      await pumpFrames(tester, 3);
      final before = pagerOf(tester).position.pixels;
      expect(isScrolling(tester), isTrue);

      final gesture = await tester.startGesture(const Offset(300, 400));
      expect(pagerOf(tester).position.pixels, before);
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump(frame);
      await gesture.moveBy(const Offset(-4, 0));
      await tester.pump(frame);
      expect(
        (pagerOf(tester).position.pixels - before).abs(),
        lessThanOrEqualTo(40),
      );
      await gesture.up();
      await tester.pumpAndSettle();

      final page = pagerOf(tester).page!;
      expect(page, closeTo(page.round(), 0.01));
      expect(viewer.index, page.round());
    });

    testWidgets('a hand-off drag that interrupts a settle takes hold, follows '
        'its finger, and lands on the page it aims at', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      viewer.zoom.panBy(const Offset(1000, 0));
      await tester.pump();
      final pager = pagerOf(tester) as MediaViewerPagerController;
      final first = await dragSlowly(tester, _third - 40);
      await first.up();
      await pumpFrames(tester, 2);
      expect(pager.isHoldingPage, isTrue);
      expect(pager.position.pixels, lessThan(400));

      final second = await tester.startGesture(const Offset(300, 400));
      await tester.pump(frame);
      final before = pager.position.pixels;
      var last = before;
      for (var i = 0; i < 20; i++) {
        await second.moveBy(const Offset(10, 0));
        await tester.pump(frame);
        if (i > 3) expect(pager.position.pixels, lessThan(last));
        last = pager.position.pixels;
      }
      expect(before - last, greaterThan(120));
      for (var i = 0; i < 8; i++) {
        await second.moveBy(Offset.zero);
        await tester.pump(frame);
      }
      await second.up();
      await tester.pumpAndSettle();

      expect(pager.page, closeTo(0, 0.01));
      expect(pager.isHoldingPage, isFalse);
      expect(viewer.index, 0);
    });

    testWidgets('a fast reverse flick after a short peek settles on the start '
        'page and never passes it', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      final gesture = await tester.startGesture(const Offset(300, 400));
      var elapsed = Duration.zero;
      Future<void> moveBy(double dx) async {
        elapsed += frame;
        await gesture.moveBy(Offset(dx, 0), timeStamp: elapsed);
        await tester.pump(frame);
      }

      for (var i = 0; i < 8; i++) {
        await moveBy(-10);
      }
      for (var i = 0; i < 5; i++) {
        await moveBy(10);
      }
      await gesture.up(timeStamp: elapsed);
      var lowest = pagerOf(tester).page!;
      for (var i = 0; i < 22; i++) {
        await tester.pump(frame);
        lowest = math.min(lowest, pagerOf(tester).page!);
      }

      expect(lowest, greaterThanOrEqualTo(1 - 1e-6));
      expect(pagerOf(tester).page, closeTo(1, 0.01));
      expect(viewer.index, 1);
    }, variant: _bothPlatforms);

    testWidgets('a reduced motion setting turned on while the viewer is open '
        'makes the next release jump', (tester) async {
      final opened = await pumpViewer(tester);
      final viewer = await pumpViewer(tester, reduceMotion: true);
      expect(viewer, same(opened));

      await swipe(tester, -60, speed: 1200);
      await tester.pump(frame);

      expect(pagerOf(tester).page, closeTo(1, 0.01));
      expect(viewer.index, 1);
    });

    testWidgets('under reduced motion a release jumps to its page', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, reduceMotion: true);

      await swipe(tester, -60, speed: 1200);
      await tester.pump(frame);

      expect(pagerOf(tester).page, closeTo(1, 0.01));
      expect(viewer.index, 1);
    });
  });

  group('the page physics', () {
    MediaViewerPagePhysics physics({
      double stiffness = 900,
      bool isInstant = false,
    }) => MediaViewerPagePhysics(
      startPage: () => 0,
      dragFrom: () => 0,
      settleSpring: SpringDescription(
        mass: 1,
        stiffness: stiffness,
        damping: 60,
      ),
      isInstant: isInstant,
    );

    test(
      'a changed spring or instant setting asks the scrollable to update',
      () {
        expect(physics(stiffness: 700).shouldUpdate(physics()), isTrue);
        expect(physics(isInstant: true).shouldUpdate(physics()), isTrue);
        expect(physics().shouldUpdate(physics()), isFalse);
      },
    );
  });

  group('the pager controller', () {
    const spring = SpringDescription(mass: 1, stiffness: 900, damping: 60);

    Future<MediaViewerPagerController> pumpLockedPager(
      WidgetTester tester, {
      required int initialPage,
      SpringDescription settleSpring = spring,
    }) async {
      final pager = MediaViewerPagerController(initialPage: initialPage)
        ..useMotion(
          duration: const Duration(seconds: 1),
          curve: Curves.linear,
          settleSpring: settleSpring,
        );
      addTearDown(pager.dispose);
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageView(
            controller: pager,
            physics: const NeverScrollableScrollPhysics(),
            pageSnapping: false,
            children: const [SizedBox(), SizedBox(), SizedBox()],
          ),
        ),
      );
      return pager;
    }

    testWidgets('a hand-off release settles on the spring, not on the page '
        'move duration', (tester) async {
      final pager = await pumpLockedPager(tester, initialPage: 1);

      pager.drag(80);
      unawaited(pager.release(0));
      for (var i = 0; i < 22; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(pager.page, closeTo(1, 0.01));
      expect(pager.isHoldingPage, isFalse);
    });

    testWidgets('a release at the last page never carries the pager past '
        'its end', (tester) async {
      final pager = await pumpLockedPager(tester, initialPage: 2);
      final end = pager.position.maxScrollExtent;

      pager.drag(-80);
      unawaited(pager.release(-2000));
      var highest = pager.position.pixels;
      for (var i = 0; i < 22; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        highest = math.max(highest, pager.position.pixels);
      }

      expect(highest, lessThanOrEqualTo(end));
      expect(pager.isHoldingPage, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a release at the first page never carries the pager before '
        'its start', (tester) async {
      final pager = await pumpLockedPager(tester, initialPage: 0);

      pager.drag(80);
      unawaited(pager.release(2000));
      var lowest = pager.position.pixels;
      for (var i = 0; i < 22; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        lowest = math.min(lowest, pager.position.pixels);
      }

      expect(lowest, greaterThanOrEqualTo(0));
      expect(pager.isHoldingPage, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a fast hand-off release back to the start page never passes '
        'it', (tester) async {
      final pager = await pumpLockedPager(tester, initialPage: 1);

      pager.drag(-40);
      unawaited(pager.release(3000));
      var lowest = pager.position.pixels;
      for (var i = 0; i < 22; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        lowest = math.min(lowest, pager.position.pixels);
      }

      expect(lowest, greaterThanOrEqualTo(400 - 1e-6));
      expect(pager.page, closeTo(1, 0.01));
    }, variant: _bothPlatforms);

    testWidgets('a fast hand-off release just inside the last page never '
        'passes its end', (tester) async {
      final pager = await pumpLockedPager(tester, initialPage: 2);
      final end = pager.position.maxScrollExtent;

      pager.drag(5);
      unawaited(pager.release(-2000));
      var highest = pager.position.pixels;
      for (var i = 0; i < 22; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        highest = math.max(highest, pager.position.pixels);
      }

      expect(highest, lessThanOrEqualTo(end + 1e-6));
      expect(pager.page, closeTo(2, 0.01));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a fast hand-off release on an overdamped spring never passes '
        'its page and does not crawl to it', (tester) async {
      final pager = await pumpLockedPager(
        tester,
        initialPage: 1,
        settleSpring: const SpringDescription(
          mass: 1,
          stiffness: 900,
          damping: 90,
        ),
      );

      pager.drag(-10);
      unawaited(pager.release(3000));
      var lowest = pager.position.pixels;
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        lowest = math.min(lowest, pager.position.pixels);
      }
      final nearPage = pager.position.pixels - 400;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        lowest = math.min(lowest, pager.position.pixels);
      }

      expect(nearPage, lessThan(4));
      expect(lowest, greaterThanOrEqualTo(400 - 1e-6));
      expect(pager.page, closeTo(1, 0.01));
    });

    testWidgets('a resize during a settle lands the pager on its page at the '
        'new width', (tester) async {
      final pager = await pumpLockedPager(tester, initialPage: 1);

      pager.drag(80);
      unawaited(pager.release(0));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      tester.view.physicalSize = const Size(300, 800);
      await tester.pumpAndSettle();

      expect(pager.position.pixels, closeTo(300, 1));
      expect(pager.isHoldingPage, isFalse);
    });

    testWidgets('a new hand-off drag during a settle keeps the pager held '
        'until its own release', (tester) async {
      final pager = MediaViewerPagerController(initialPage: 1)
        ..useMotion(
          duration: const Duration(milliseconds: 200),
          curve: Curves.linear,
          settleSpring: const SpringDescription(
            mass: 1,
            stiffness: 900,
            damping: 60,
          ),
        );
      addTearDown(pager.dispose);
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageView(
            controller: pager,
            physics: const NeverScrollableScrollPhysics(),
            pageSnapping: false,
            children: const [SizedBox(), SizedBox(), SizedBox()],
          ),
        ),
      );

      pager.drag(80);
      unawaited(pager.release(0));
      await tester.pump(const Duration(milliseconds: 30));
      pager.drag(20);
      await tester.pump(const Duration(milliseconds: 16));

      expect(pager.isHoldingPage, isTrue);
      unawaited(pager.release(0));
      await tester.pumpAndSettle();
      expect(pager.isHoldingPage, isFalse);
      expect(pager.page, 1);
    });
  });

  group('page by a button while zoomed', () {
    testWidgets('the outgoing page keeps its zoom until the move settles', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();

      await tester.tap(sideButton('Next'));
      for (var i = 0; i < 60 && pagerOf(tester).page! < 1.7; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(pagerOf(tester).page, greaterThan(1.6));
      expect(viewer.index, 1);
      expect(viewer.zoom.scale, closeTo(2, 1e-6));
      await tester.pumpAndSettle();
      expect(viewer.index, 2);
      expect(viewer.zoom.scale, 1);
    });
  });

  group('a thumbnail whose picture fails', () {
    testWidgets('shows a failed look and raises no unhandled error', (
      tester,
    ) async {
      await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(pictures[0]),
          const MediaViewerItem.image(BrokenPicture()),
          MediaViewerItem.image(pictures[2]),
        ],
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: thumbnail(1),
          matching: find.byType(MediaPlaceholder),
        ),
        findsOneWidget,
      );
    });
  });

  group('step by the side buttons', () {
    testWidgets('the next button moves to the next item, and the previous '
        'button is absent on the first item', (tester) async {
      final viewer = await pumpViewer(tester);
      expect(sideButton('Previous'), findsNothing);

      await tester.tap(sideButton('Next'));
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(pictureOf(1), findsOneWidget);
      expect(sideButton('Previous'), findsOneWidget);
    });

    testWidgets('the next button is absent on the last item', (tester) async {
      await pumpViewer(tester, initialIndex: 3);

      expect(sideButton('Next'), findsNothing);
      expect(sideButton('Previous'), findsOneWidget);
    });

    testWidgets('keyboard and focus: focus on a step button that leaves at '
        'an end moves to the other step button', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 2);
      bool isFocusIn(Finder finder) => find
          .descendant(
            of: finder,
            matching: find.byElementPredicate(
              (element) => identical(
                element,
                FocusManager.instance.primaryFocus?.context,
              ),
            ),
          )
          .evaluate()
          .isNotEmpty;
      Focus.of(
        tester.element(
          find.descendant(of: sideButton('Next'), matching: find.byType(Icon)),
        ),
      ).requestFocus();
      await tester.pump();
      expect(isFocusIn(sideButton('Next')), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(viewer.index, 3);
      expect(sideButton('Next'), findsNothing);
      expect(isFocusIn(sideButton('Previous')), isTrue);
    });

    testWidgets('under right-to-left text the buttons mirror', (tester) async {
      await pumpViewer(tester, initialIndex: 1, direction: TextDirection.rtl);

      final previous = tester.getCenter(sideButton('Previous'));
      final next = tester.getCenter(sideButton('Next'));
      expect(previous.dx, greaterThan(200));
      expect(next.dx, lessThan(200));
    });

    testWidgets("each button keeps a 44 logical px target at the viewer's "
        'sides', (tester) async {
      await pumpViewer(tester, initialIndex: 1);

      expect(
        tester.getSize(sideButton('Next')).shortestSide,
        greaterThanOrEqualTo(44),
      );
      expect(tester.getCenter(sideButton('Next')).dy, 400);
    });

    testWidgets('under reduced motion a button press jumps to the item', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, reduceMotion: true);

      await tester.tap(sideButton('Next'));
      await tester.pump();

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
    });
  });

  group('pick an item from the strip', () {
    String? focusedThumbnail() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumInkWell>()
        ?.semantics
        ?.label;

    Future<void> tabTo(WidgetTester tester, String label) async {
      for (var i = 0; i < 60 && focusedThumbnail() != label; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
    }

    Color? ringColor(WidgetTester tester, Finder thumb) {
      Color? color;
      expect(
        tester.renderObject(
          find.descendant(of: thumb, matching: find.byType(StratumFocusBorder)),
        ),
        paints..everything((method, arguments) {
          if (method == #drawDRRect) {
            color = arguments.whereType<Paint>().single.color;
          }
          return true;
        }),
      );
      return color;
    }

    testWidgets('keyboard and focus: Tab walks the thumbnails in order after '
        'the buttons, the focused one shows a ring and scrolls into view, '
        'and Enter picks it', (tester) async {
      final viewer = await pumpViewer(tester, items: twenty);
      final strip = find.byType(MediaViewerStrip);
      final idle = ringColor(tester, labeledThumbnail(3, 20));

      await tabTo(tester, 'Image 1 of 20');
      expect(focusedThumbnail(), 'Image 1 of 20');
      expect(sideButton('Next'), findsOneWidget);
      for (var place = 2; place <= 4; place++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusedThumbnail(), 'Image $place of 20');
      }
      await tester.pumpAndSettle();
      expect(ringColor(tester, labeledThumbnail(3, 20)), isNot(idle));

      await tabTo(tester, 'Image 13 of 20');
      await tester.pumpAndSettle();

      expect(focusedThumbnail(), 'Image 13 of 20');
      expect(stripPixels(tester), greaterThan(0));
      expect(
        tester
            .getRect(strip)
            .contains(tester.getRect(labeledThumbnail(12, 20)).center),
        isTrue,
      );
      expect(viewer.index, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(viewer.index, 12);
      expect(pagerOf(tester).page, 12);
      expect(tester.getCenter(labeledThumbnail(12, 20)).dx, closeTo(200, 1));
    });

    testWidgets('a thumbnail tap moves to its item', (tester) async {
      final viewer = await pumpViewer(tester);
      expect(find.byType(MediaViewerStrip), findsOneWidget);

      await tester.tap(thumbnail(2));
      await tester.pumpAndSettle();

      expect(viewer.index, 2);
      expect(pictureOf(2), findsOneWidget);
    });

    testWidgets('a thumbnail shows its preview until the picture loads, then '
        'the picture', (tester) async {
      final items = await slowFirst(tester);
      await pumpViewer(tester, items: items);
      await tester.pump();

      expect(drawnWidths(tester, thumbnail(0)), [8]);

      gated.open();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(drawnWidths(tester, thumbnail(0)), [16]);
    });

    testWidgets('mid-fade a thumbnail draws both preview and picture', (
      tester,
    ) async {
      final items = await slowFirst(tester);
      await pumpViewer(tester, items: items);
      await tester.pump();

      gated.open();
      await tester.pump();
      await tester.pump();
      await tester.pump(_fade ~/ 2);

      expect(drawnWidths(tester, thumbnail(0)), unorderedEquals([8, 16]));
    });

    testWidgets("under reduced motion a thumbnail's picture replaces the "
        'preview at once', (tester) async {
      final items = await slowFirst(tester);
      await pumpViewer(tester, items: items, reduceMotion: true);
      await tester.pump();

      gated.open();
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(drawnWidths(tester, thumbnail(0)), [16]);
    });

    testWidgets('a thumbnail with no preview shows the picture', (
      tester,
    ) async {
      final items = await slowFirst(tester, withPreview: false);
      await pumpViewer(tester, items: items, settles: false);
      await tester.pump();

      expect(drawnWidths(tester, thumbnail(0)), isEmpty);

      gated.open();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(drawnWidths(tester, thumbnail(0)), [16]);
    });

    testWidgets('a page change loads only the arriving picture, no '
        'thumbnail again', (tester) async {
      late List<SlowPicture> slow;
      final viewer = await pumpViewer(
        tester,
        items: () {
          slow = [for (final picture in pictures) SlowPicture(picture.image)];
          return [for (final picture in slow) MediaViewerItem.image(picture)];
        },
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      SlowPicture.loads = 0;

      await tester.tap(thumbnail(1));
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(SlowPicture.loads, 1);
    });

    testWidgets('a far thumbnail jumps to its item and builds no page '
        'between', (tester) async {
      final viewer = await pumpViewer(tester);
      final built = <int>{};

      await tester.tap(thumbnail(3));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        built.addAll(
          tester
              .widgetList<MediaViewerPage>(find.byType(MediaViewerPage))
              .map((page) => page.position - 1),
        );
      }

      expect(viewer.index, 3);
      expect(built, isNot(contains(1)));
      expect(built, isNot(contains(2)));
    });

    testWidgets('every other thumbnail is a 3:4 portrait crop with the '
        'smallest corner radius and the current one is as tall, widened to '
        'its picture, with no border', (tester) async {
      await pumpViewer(tester, initialIndex: 1);

      final others = [0, 2, 3];
      for (final index in others) {
        final size = cropSize(tester, thumbnail(index));
        expect(size.width / size.height, closeTo(3 / 4, 0.001));
      }
      final other = cropSize(tester, thumbnail(0));
      final current = cropSize(tester, thumbnail(1));
      expect(current.height, other.height);
      expect(current.width, closeTo(other.height * 64 / 48, 0.5));
      final smallest = StratumTheme.of(tester.element(thumbnail(0))).radius.xs2;
      for (final index in [0, 1]) {
        final clip = tester.widget<ClipRRect>(cropOf(thumbnail(index)));
        expect(clip.borderRadius, BorderRadius.circular(smallest));
      }
      expect(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).border != null,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('the current thumbnail is at least one and a quarter and at '
        'most two times as wide as the others', (tester) async {
      final wide = ReadyPicture(await decodedImage(tester, 400, 48));
      final tall = ReadyPicture(await decodedImage(tester, 24, 48));
      final viewer = await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(wide),
          MediaViewerItem.image(tall),
          MediaViewerItem.image(pictures[2]),
        ],
      );
      final other = cropSize(tester, thumbnail(2)).width;

      expect(cropSize(tester, thumbnail(0)).width, closeTo(2 * other, 0.01));

      viewer.showItem(1);
      await tester.pumpAndSettle();

      expect(cropSize(tester, thumbnail(1)).width, closeTo(1.25 * other, 0.01));
    });

    final shapeless = <String, MediaViewerItem Function(ui.Image)>{
      'of a file mark': (_) => MediaViewerItem.file(
        MediaViewerFile.bytes(Uint8List(8), name: 'song.mp3'),
      ),
      'of a failed picture': (_) =>
          const MediaViewerItem.image(BrokenPicture()),
      'of a picture still loading': (image) =>
          MediaViewerItem.image(GatedPicture(image)),
    };
    for (final MapEntry(key: name, value: itemOf) in shapeless.entries) {
      testWidgets('the current thumbnail $name is 8 to 7 at any strip height, '
          '64 by 56 in the default strip', (tester) async {
        final image = await decodedImage(tester, 96, 48);
        List<MediaViewerItem> items() => [
          itemOf(image),
          MediaViewerItem.image(pictures[1]),
        ];

        await pumpViewer(tester, items: items, settles: false);
        final size = cropSize(tester, thumbnail(0));
        expect(size.width, closeTo(64, 0.01));
        expect(size.height, 56);
        expect(
          find.descendant(
            of: thumbnail(0),
            matching: find.byType(MediaPlaceholder),
          ),
          name == 'of a failed picture' ? findsOneWidget : findsNothing,
        );

        await tester.pumpWidget(const SizedBox());
        await pumpViewer(
          tester,
          items: items,
          settles: false,
          themes: StratumThemeSet.fromConfig(
            StratumThemeConfig.parse(
              base: const StratumThemeSource(
                id: 'stratum-default',
                folder: 'packages/flutter_stratum_ui/assets/themes/default',
                yaml: defaultThemeSource,
              ),
              layers: [
                StratumThemeSource(
                  id: 'tall-strip',
                  folder: 'assets/themes/tall-strip',
                  yaml:
                      '${defaultThemeSource.split('\n').first}\n'
                      'space:\n  6xl: 70',
                ),
              ],
            ),
          ),
        );
        final taller = cropSize(tester, thumbnail(0));
        expect(taller.width, closeTo(80, 0.01));
        expect(taller.height, 70);
      });
    }

    for (final (name, width, end) in [
      ('portrait', 24, 52.5),
      ('wide', 96, 84.0),
    ]) {
      for (final reduceMotion in [false, true]) {
        final move = reduceMotion
            ? 'under reduced motion takes at once'
            : 'eases to';
        testWidgets('the current thumbnail $move the shape of a $name picture '
            'that arrives, centered all the way', (tester) async {
          final picture = GatedPicture(await decodedImage(tester, width, 48));
          await pumpViewer(
            tester,
            reduceMotion: reduceMotion,
            items: () => [
              MediaViewerItem.image(pictures[0]),
              MediaViewerItem.image(picture),
              MediaViewerItem.image(pictures[2]),
            ],
            initialIndex: 1,
            settles: false,
          );
          final widths = [cropSize(tester, thumbnail(1)).width];

          picture.open();
          for (var i = 0; i < 40; i++) {
            await tester.pump(_frame);
            widths.add(cropSize(tester, thumbnail(1)).width);
            expect(tester.getCenter(thumbnail(1)).dx, closeTo(200, 0.5));
          }

          expect(widths.first, closeTo(64, 0.01));
          expect(widths.last, closeTo(end, 0.01));
          final between = widths.where(
            (width) =>
                (width - widths.first).abs() > 0.01 &&
                (width - end).abs() > 0.01,
          );
          expect(between, reduceMotion ? isEmpty : isNotEmpty);
          for (final width in between) {
            expect(
              width,
              inInclusiveRange(math.min(64, end), math.max(64, end)),
            );
          }
        });
      }
    }

    for (final start in [0, 1, 2]) {
      testWidgets('with three items the current thumbnail sits at the '
          'center of the viewer on open at item ${start + 1} and after a '
          'pick of each item', (tester) async {
        await pumpViewer(tester, count: 3, initialIndex: start);

        expect(tester.getCenter(thumbnail(start)).dx, closeTo(200, 0.5));
        for (final index in [0, 1, 2]) {
          await tester.tap(thumbnail(index));
          await tester.pumpAndSettle();
          expect(tester.getCenter(thumbnail(index)).dx, closeTo(200, 0.5));
        }
      });
    }

    testWidgets('the current thumbnail has the same gap on each side as two '
        'others have between them', (tester) async {
      await pumpViewer(tester, initialIndex: 1);

      final before =
          cropRect(tester, thumbnail(1)).left -
          cropRect(tester, thumbnail(0)).right;
      final after =
          cropRect(tester, thumbnail(2)).left -
          cropRect(tester, thumbnail(1)).right;
      final between =
          cropRect(tester, thumbnail(3)).left -
          cropRect(tester, thumbnail(2)).right;

      expect(before, closeTo(between, 0.01));
      expect(after, closeTo(between, 0.01));
    });

    testWidgets("mid-swipe the next thumbnail's width is strictly between "
        'its portrait crop and its widened width', (tester) async {
      await pumpViewer(tester);
      final narrow = cropSize(tester, thumbnail(3)).width;
      final widened = cropSize(tester, thumbnail(0)).width;

      final gesture = await tester.startGesture(const Offset(300, 400));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(-16, 0));
        await tester.pump(_frame);
      }

      expect(pagerOf(tester).page, allOf(greaterThan(0.2), lessThan(0.8)));
      final next = cropSize(tester, thumbnail(1));
      expect(next.width, allOf(greaterThan(narrow), lessThan(widened)));
      final current = cropSize(tester, thumbnail(0));
      expect(current.width, allOf(greaterThan(narrow), lessThan(widened)));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('after the settle the current thumbnail is widened and the '
        'strip centers it', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 5, items: twenty);
      final narrow = cropSize(tester, labeledThumbnail(7, 20)).width;

      await swipe(tester, -(_third + 20));
      await tester.pumpAndSettle();

      expect(viewer.index, 6);
      final current = labeledThumbnail(6, 20);
      expect(cropSize(tester, current).width, greaterThanOrEqualTo(1.25 * 42));
      expect(tester.getCenter(current).dx, closeTo(200, 1));
      expect(cropSize(tester, labeledThumbnail(5, 20)).width, narrow);
    });

    testWidgets('a thumbnail tap one place away widens it during the page '
        'move', (tester) async {
      await pumpViewer(tester, initialIndex: 5, items: twenty);
      final narrow = cropSize(tester, labeledThumbnail(7, 20)).width;
      final widened = cropSize(tester, labeledThumbnail(5, 20)).width;

      await tester.tap(labeledThumbnail(6, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        cropSize(tester, labeledThumbnail(6, 20)).width,
        allOf(greaterThan(narrow), lessThan(widened)),
      );
      await tester.pumpAndSettle();
      expect(cropSize(tester, labeledThumbnail(6, 20)).width, widened);
    });

    testWidgets('a thumbnail tap three places away still widens it and '
        'scrolls the strip over the normal motion', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final start = stripPixels(tester);
      final narrow = cropSize(tester, labeledThumbnail(9, 20)).width;
      final widened = cropSize(tester, labeledThumbnail(8, 20)).width;

      await tester.tap(labeledThumbnail(11, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final mid = stripPixels(tester);
      final width = cropSize(tester, labeledThumbnail(11, 20)).width;
      await tester.pumpAndSettle();
      final end = stripPixels(tester);

      expect(viewer.index, 11);
      expect(width, allOf(greaterThan(narrow), lessThan(widened)));
      expect(mid, allOf(greaterThan(start), lessThan(end)));
      expect(end, closeTo(start + 3 * _slot, 0.01));
    });

    testWidgets('a strip drag makes the thumbnail under the middle the '
        'current item at once, with the pager jumped and no move running', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final indexes = <int>[viewer.index];

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(-8, 0));
        await tester.pump(_frame);
        if (viewer.index != indexes.last) indexes.add(viewer.index);
      }

      expect(indexes, [8, 9, 10]);
      expect(find.text('11 of 20'), findsOneWidget);
      expect(pagerOf(tester).page, 10);
      expect(holdingPage(tester), isFalse);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a strip drag by a stylus makes the thumbnail under the '
        'middle the current item', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
        kind: PointerDeviceKind.stylus,
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump(_frame);

      expect(viewer.index, 10);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(viewer.index, 10);
      expect(tester.getCenter(labeledThumbnail(10, 20)).dx, closeTo(200, 1));
    });

    testWidgets('a strip drag by a mouse makes the thumbnail under the middle '
        'the current item at once, and its release settles centered', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final indexes = <int>[viewer.index];

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(-8, 0));
        await tester.pump(_frame);
        if (viewer.index != indexes.last) indexes.add(viewer.index);
      }

      expect(indexes, [8, 9, 10]);
      expect(pagerOf(tester).page, 10);
      expect(holdingPage(tester), isFalse);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(viewer.index, 10);
      expect(tester.getCenter(labeledThumbnail(10, 20)).dx, closeTo(200, 1));
    });

    testWidgets('a strip drag by a mouse button other than the primary one '
        'moves nothing', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final start = stripPixels(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump(_frame);

      expect(stripPixels(tester), start);
      expect(viewer.index, 8);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(viewer.index, 8);
    });

    testWidgets('a mouse click on a thumbnail still picks it', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);

      await tester.tapAt(
        tester.getCenter(labeledThumbnail(10, 20)),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(viewer.index, 10);
      expect(tester.getCenter(labeledThumbnail(10, 20)).dx, closeTo(200, 1));
    });

    testWidgets('a mouse drag scrolls no layout list outside the viewer, '
        'while a touch drag does', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 200,
            height: 300,
            child: CustomScrollViewLayout(
              controller: controller,
              children: [
                for (var i = 0; i < 20; i++) const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      );
      final at = tester.getCenter(find.byType(CustomScrollViewLayout));

      final mouse = await tester.startGesture(
        at,
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(0, -kTouchSlop - 2));
      await mouse.moveBy(const Offset(0, -80));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
      expect(controller.offset, 0);

      await tester.dragFrom(at, const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
    });

    testWidgets('a trackpad pan on the strip makes the thumbnail under the '
        'middle the current item', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      final at = tester.getCenter(find.byType(MediaViewerStrip));

      await gesture.panZoomStart(at);
      for (var i = 1; i <= 12; i++) {
        await gesture.panZoomUpdate(
          at,
          pan: Offset(-8.0 * i, 0),
          timeStamp: _frame * i,
        );
        await tester.pump(_frame);
      }
      await gesture.panZoomEnd(timeStamp: _frame * 13);
      await tester.pumpAndSettle();

      expect(viewer.index, 11);
      expect(pagerOf(tester).page, viewer.index);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(200, 1),
      );
    });

    testWidgets('a second finger swiping the pager in the middle of a strip '
        'scrub leaves the pager on the page the item in view is', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final scrub = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
        pointer: 1,
      );
      await scrub.moveBy(const Offset(-kTouchSlop - 2, 0));
      await scrub.moveBy(const Offset(-80, 0));
      await tester.pump(_frame);
      expect(viewer.index, 10);

      final swipe = await tester.startGesture(
        const Offset(300, 400),
        pointer: 2,
      );
      for (var i = 0; i < 12; i++) {
        await swipe.moveBy(const Offset(-20, 0));
        await tester.pump(_frame);
      }
      await swipe.up();
      await scrub.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(holdingPage(tester), isFalse);
      expect(pagerOf(tester).page, viewer.index);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(200, 1),
      );
    });

    testWidgets('while the strip is dragged every thumbnail draws at one '
        'width, and the current one widens again when it rests', (
      tester,
    ) async {
      await pumpViewer(tester, initialIndex: 8, items: twenty);
      final widened = cropSize(tester, labeledThumbnail(8, 20)).width;
      final narrow = cropSize(tester, labeledThumbnail(9, 20)).width;
      expect(widened, greaterThan(narrow));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(_fade);
      await tester.pump(_fade);

      for (final index in [6, 7, 8, 9, 10]) {
        expect(cropSize(tester, labeledThumbnail(index, 20)).width, narrow);
      }
      await gesture.up();
      await tester.pumpAndSettle();

      final picked = pagerOf(tester).page!.round();
      expect(cropSize(tester, labeledThumbnail(picked, 20)).width, widened);
      expect(cropSize(tester, labeledThumbnail(picked + 1, 20)).width, narrow);
    });

    testWidgets('a strip drag of about 1.8 thumbnails, released, settles '
        'centered on the second-next thumbnail on the page spring, and the '
        'pager rests on that item', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final start = stripPixels(tester);
      final offsets = <double>[];

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(stripPixels(tester) - start, closeTo(80, 2));
      await gesture.up();
      for (var i = 0; i < 60; i++) {
        await tester.pump(_frame);
        offsets.add(stripPixels(tester));
      }

      expect(viewer.index, 10);
      expect(pagerOf(tester).page, 10);
      expect(holdingPage(tester), isFalse);
      final current = labeledThumbnail(10, 20);
      expect(tester.getCenter(current).dx, closeTo(200, 1));
      final end = offsets.last;
      expect(end, closeTo(start + 2 * _slot, 0.5));
      final travelling = offsets.where(
        (offset) => offset > start + 82 && offset < end - 0.5,
      );
      expect(travelling.length, greaterThan(3));
      expect(offsets.every((offset) => offset <= end + 0.01), isTrue);
    });

    testWidgets('a viewer closed while the strip eases to a far thumbnail '
        'raises no error', (tester) async {
      await pumpViewer(tester, initialIndex: 8, items: twenty);

      await tester.tap(labeledThumbnail(11, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
    });

    testWidgets('a strip fling over many items starts one full-size decode, '
        "the resting item's, and shows the others from their thumbnails", (
      tester,
    ) async {
      imageCache
        ..clear()
        ..clearLiveImages();
      late List<MediaViewerItem> made;
      final viewer = await pumpViewer(
        tester,
        items: () => made = [
          for (var i = 0; i < 30; i++)
            MediaViewerItem.image(_Recorded(pictures[i % 4].image, i, (_) {})),
        ],
      );
      Future<Set<int>> fullyDecoded() async => {
        for (var i = 0; i < made.length; i++)
          if (await _isFullyDecoded(made[i].picture!)) i,
      };
      expect(await fullyDecoded(), {0});
      final indexes = <int>[viewer.index];

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(-500, 0),
        2500,
      );
      for (var i = 0; i < 40; i++) {
        await tester.pump(_frame);
        if (viewer.index != indexes.last) indexes.add(viewer.index);
        expect(
          (await fullyDecoded()).difference({0, viewer.index}),
          isEmpty,
          reason: 'frame $i at item ${viewer.index}',
        );
      }
      await tester.pumpAndSettle();

      expect(indexes.length, greaterThan(6));
      expect(viewer.index, greaterThan(8));
      expect(await fullyDecoded(), {0, viewer.index});
    });

    testWidgets('a strip drag shows an item reached by it at once, and its '
        'full picture arrives only when the strip rests', (tester) async {
      late List<MediaViewerItem> made;
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: () => made = [
          for (var i = 0; i < 20; i++)
            MediaViewerItem.image(_Recorded(pictures[i % 4].image, i, (_) {})),
        ],
      );
      imageCache
        ..clear()
        ..clearLiveImages();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump(_frame);

      expect(viewer.index, 10);
      expect(await _isFullyDecoded(made[10].picture!), isFalse);
      expect(
        find.descendant(
          of: find.byType(MediaViewerPage),
          matching: find.byType(RawImage),
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pumpAndSettle();

      expect(await _isFullyDecoded(made[10].picture!), isTrue);
    });

    testWidgets('a strip touched again with no item change keeps the full '
        'picture of the item it reached before', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: () => [
          for (var i = 0; i < 20; i++)
            MediaViewerItem.image(_Recorded(pictures[i % 4].image, i, (_) {})),
        ],
      );
      final strip = tester.getCenter(find.byType(MediaViewerStrip));
      final first = await tester.startGesture(strip);
      await first.moveBy(const Offset(-kTouchSlop - 2, 0));
      await first.moveBy(const Offset(-80, 0));
      await tester.pump(_frame);
      await first.up();
      await tester.pumpAndSettle();
      final fullPicture = find.descendant(
        of: find.byType(MediaViewerPage),
        matching: find.byType(CoverPicture),
      );
      expect(viewer.index, 10);
      expect(fullPicture, findsOneWidget);

      final second = await tester.startGesture(strip);
      await second.moveBy(const Offset(-kTouchSlop - 2, 0));
      await tester.pump(_frame);

      expect(viewer.index, 10);
      expect(fullPicture, findsOneWidget);
      await second.up();
      await tester.pumpAndSettle();
    });

    testWidgets("a strip thumbnail decodes at the widest thumbnail's box", (
      tester,
    ) async {
      await pumpViewer(tester, initialIndex: 1);

      for (final index in [0, 1]) {
        final picture = tester.widget<OctoImage>(
          find.descendant(
            of: thumbnail(index),
            matching: find.byType(OctoImage),
          ),
        );
        final decode = picture.image as CoverResizeImage;
        expect(decode.box, const Size(2 * 42, 56));
        expect(decode.widthPx, CoverResizeImage.stepAtLeast(2 * 42));
        expect(decode.heightPx, CoverResizeImage.stepAtLeast(56));
      }
    });

    testWidgets('the thumbnail height and the strip box come from the space '
        'tokens', (tester) async {
      await pumpViewer(tester);

      final space = StratumTheme.of(tester.element(thumbnail(0))).space;
      expect(space.xl6, 56);
      expect(space.xs3, 6);
      expect(cropSize(tester, thumbnail(0)).height, space.xl6);
      expect(
        tester.getSize(find.byType(MediaViewerStrip)).height,
        space.xl6 + 2 * space.xs3,
      );
    });

    testWidgets('a single item with no preview starts no thumbnail decode on '
        'open', (tester) async {
      imageCache
        ..clear()
        ..clearLiveImages();
      final picture = PendingPicture();
      await pumpViewer(
        tester,
        items: () => [MediaViewerItem.image(picture)],
        settles: false,
      );

      expect(await _isFullyDecoded(picture), isTrue);
      expect(await _isThumbnailDecoded(picture), isFalse);
    });

    testWidgets('a window resize during a strip drag leaves the drag going and '
        'a release settles on one thumbnail', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      tester.view.physicalSize = const Size(360, 800);
      await tester.pump();
      await tester.pump();
      final resized = stripPixels(tester);
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();

      expect(stripPixels(tester) - resized, closeTo(40, 2));
      await gesture.up();
      for (var i = 0; i < 60; i++) {
        await tester.pump(_frame);
      }

      expect(pagerOf(tester).page, viewer.index);
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(180, 1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a strip fling steps through the items and settles on one '
        'thumbnail while the neighbors differ in aspect', (tester) async {
      final wide = ReadyPicture(await decodedImage(tester, 96, 48));
      final square = ReadyPicture(await decodedImage(tester, 48, 48));
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: () => [
          for (var i = 0; i < 20; i++)
            MediaViewerItem.image(i.isEven ? wide : square),
        ],
      );
      final indexes = <int>[viewer.index];
      final offsets = <double>[];

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(-200, 0),
        1500,
      );
      for (var i = 0; i < 90; i++) {
        await tester.pump(_frame);
        if (viewer.index != indexes.last) indexes.add(viewer.index);
        offsets.add(stripPixels(tester));
      }

      final picked = indexes.last;
      expect(picked, 16);
      expect(indexes.length, greaterThan(2));
      expect(indexes, orderedEquals([...indexes]..sort()));
      expect(pagerOf(tester).page, picked);
      expect(
        tester.getCenter(labeledThumbnail(picked, 20)).dx,
        closeTo(200, 1),
      );
      expect(offsets.every((offset) => offset <= offsets.last + 0.01), isTrue);
    });

    testWidgets("an arriving thumbnail keeps the aspect of its picture's "
        'first decode and never narrows when a later decode lands', (
      tester,
    ) async {
      final first = await decodedImage(tester, 60, 48);
      final later = await decodedImage(tester, 64, 48);
      await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(pictures[0]),
          MediaViewerItem.image(_Drifting(first, later)),
          MediaViewerItem.image(pictures[2]),
        ],
      );
      final widths = <double>[];

      final gesture = await tester.startGesture(const Offset(300, 400));
      for (var i = 0; i < 14; i++) {
        await gesture.moveBy(const Offset(-24, 0));
        await tester.pump(_frame);
        widths.add(cropSize(tester, thumbnail(1)).width);
      }
      await gesture.up();
      for (var i = 0; i < 40; i++) {
        await tester.pump(_frame);
        widths.add(cropSize(tester, thumbnail(1)).width);
      }

      for (var i = 1; i < widths.length; i++) {
        expect(widths[i], greaterThanOrEqualTo(widths[i - 1] - 0.001));
      }
      expect(widths.last, closeTo(56 * 60 / 48, 0.01));
    });

    testWidgets('a strip drag toward the start reaches the first item', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 5, items: twenty);

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(700, 0),
        600,
      );
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(pagerOf(tester).page, 0);
      expect(tester.getCenter(labeledThumbnail(0, 20)).dx, closeTo(200, 1));

      await tester.tap(sideButton('Next'));
      await tester.pumpAndSettle();
      expect(viewer.index, 1);
      expect(tester.getCenter(labeledThumbnail(1, 20)).dx, closeTo(200, 1));
    }, variant: _bothPlatforms);

    testWidgets('a strip drag toward the end reaches the last item', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 14, items: twenty);

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(-700, 0),
        600,
      );
      await tester.pumpAndSettle();

      expect(viewer.index, 19);
      expect(pagerOf(tester).page, 19);
      expect(tester.getCenter(labeledThumbnail(19, 20)).dx, closeTo(200, 1));

      await tester.tap(sideButton('Previous'));
      await tester.pumpAndSettle();
      expect(viewer.index, 18);
      expect(tester.getCenter(labeledThumbnail(18, 20)).dx, closeTo(200, 1));
    }, variant: _bothPlatforms);

    for (final (name, start, nudge) in [
      ('first', 0, -10.0),
      ('last', 19, 10.0),
    ]) {
      testWidgets('a 10 px nudge of the strip at the $name item leaves the '
          'item where it is', (tester) async {
        final viewer = await pumpViewer(
          tester,
          initialIndex: start,
          items: twenty,
        );

        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(MediaViewerStrip)),
        );
        await gesture.moveBy(Offset(nudge.sign * (kTouchSlop + 2), 0));
        await gesture.moveBy(Offset(nudge, 0));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(viewer.index, start);
        expect(pagerOf(tester).page, start);
      }, variant: _bothPlatforms);
    }

    testWidgets('a hard fling toward the end of a strip whose last thumbnail '
        'is 2:1 lands on the last item and moves no strip frame without '
        'motion', (tester) async {
      final wide = ReadyPicture(await decodedImage(tester, 96, 48));
      final viewer = await pumpViewer(
        tester,
        initialIndex: 12,
        items: () => [
          for (var i = 0; i < 20; i++)
            MediaViewerItem.image(i.isOdd ? wide : pictures[i % 4]),
        ],
      );
      final offsets = <double>[];

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(-300, 0),
        3000,
      );
      offsets.add(stripPixels(tester));
      for (var i = 0; i < 120; i++) {
        await tester.pump(_frame);
        offsets.add(stripPixels(tester));
      }

      expect(viewer.index, 19);
      expect(tester.getCenter(labeledThumbnail(19, 20)).dx, closeTo(200, 1));
      for (var i = 1; i < offsets.length; i++) {
        expect(offsets[i] - offsets[i - 1], lessThan(80));
      }
      await tester.tap(sideButton('Previous'));
      await tester.pumpAndSettle();
      expect(viewer.index, 18);
    }, variant: _bothPlatforms);

    testWidgets('a strip pulled past its start lands on the first item and '
        'a later press of Next moves on', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1, items: twenty);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(kTouchSlop + 2, 0));
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(30, 0));
        await tester.pump(_frame);
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(tester.getCenter(labeledThumbnail(0, 20)).dx, closeTo(200, 1));
      await tester.tap(sideButton('Next'));
      await tester.pumpAndSettle();
      expect(viewer.index, 1);
      expect(tester.getCenter(labeledThumbnail(1, 20)).dx, closeTo(200, 1));
    }, variant: _bothPlatforms);

    testWidgets('catching a strip fling and dragging it on follows the '
        'thumbnail under the middle and ends centered on one', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);
      final indexes = <int>[viewer.index];
      void sample() {
        if (viewer.index != indexes.last) indexes.add(viewer.index);
      }

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(-120, 0),
        1500,
      );
      await tester.pump(const Duration(milliseconds: 60));
      sample();
      final caught = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await tester.pump(_frame);
      sample();
      await caught.moveBy(const Offset(-kTouchSlop - 2, 0));
      await caught.moveBy(const Offset(-60, 0));
      await tester.pump(_frame);
      sample();
      await caught.up();
      for (var i = 0; i < 90; i++) {
        await tester.pump(_frame);
        sample();
      }

      expect(indexes.length, greaterThan(1));
      expect(indexes, orderedEquals([...indexes]..sort()));
      expect(pagerOf(tester).page, indexes.last);
      expect(
        tester.getCenter(labeledThumbnail(indexes.last, 20)).dx,
        closeTo(200, 1),
      );
    });

    testWidgets('releasing a caught strip fling settles on the thumbnail '
        'then nearest the middle, not where the fling was headed', (
      tester,
    ) async {
      final viewer = await pumpViewer(tester, initialIndex: 8, items: twenty);

      await tester.fling(
        find.byType(MediaViewerStrip),
        const Offset(-120, 0),
        1500,
      );
      await tester.pump(const Duration(milliseconds: 60));
      final caught = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await tester.pump(_frame);
      final underMiddle = stripPixels(tester);
      await caught.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 10);
      expect(stripPixels(tester), closeTo(underMiddle, _slot + 1));
      expect(
        tester.getCenter(labeledThumbnail(viewer.index, 20)).dx,
        closeTo(200, 1),
      );
    });

    testWidgets('a thumbnail that widens loads its picture once', (
      tester,
    ) async {
      final wide = await decodedImage(tester, 96, 48);
      final loads = <int>[];
      await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(pictures[0]),
          MediaViewerItem.image(_Recorded(wide, 1, loads.add)),
          MediaViewerItem.image(pictures[2]),
        ],
      );
      loads.clear();

      await swipe(tester, -(_third + 20));
      await tester.pumpAndSettle();

      expect(cropSize(tester, thumbnail(1)).width, closeTo(2 * 42, 0.01));
      expect(loads.length, 1);
    });

    testWidgets('a picture decoded for real shows in its thumbnail and widens '
        'it', (tester) async {
      final bytes = (await tester.runAsync(() async {
        final image = await createTestImage(width: 96, height: 48);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      }))!;
      await pumpViewer(
        tester,
        items: () => [
          for (var i = 0; i < 4; i++) MediaViewerItem.image(MemoryImage(bytes)),
        ],
        settles: false,
      );
      // The decode ends off the test's clock.
      double width() => cropSize(tester, thumbnail(0)).width;
      for (var i = 0; i < 500 && (width() - 2 * 42).abs() > 1; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(_frame);
      }

      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(MediaPlaceholder),
        ),
        findsNothing,
      );
      expect(drawnWidths(tester, thumbnail(0)), isNotEmpty);
      expect(width(), closeTo(2 * 42, 1));
    });

    testWidgets('reduced motion: a thumbnail tap, a strip drag, and a '
        'strip release jump', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: twenty,
        reduceMotion: true,
      );
      final start = stripPixels(tester);
      final widened = cropSize(tester, labeledThumbnail(8, 20)).width;
      final narrow = cropSize(tester, labeledThumbnail(9, 20)).width;

      await tester.tap(labeledThumbnail(11, 20));
      await tester.pump();

      expect(cropSize(tester, labeledThumbnail(11, 20)).width, widened);
      expect(stripPixels(tester), closeTo(start + 3 * _slot, 0.01));
      expect(viewer.index, 11);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();

      expect(viewer.index, 13);
      expect(pagerOf(tester).page, 13);
      expect(cropSize(tester, labeledThumbnail(13, 20)).width, narrow);
      await gesture.up();
      await tester.pump();
      await tester.pump();

      expect(stripPixels(tester), closeTo(start + 5 * _slot, 0.5));
      expect(viewer.index, 13);
      expect(cropSize(tester, labeledThumbnail(13, 20)).width, widened);
    });

    testWidgets('reduced motion: a strip drag by a mouse and its release '
        'jump', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: twenty,
        reduceMotion: true,
      );
      final start = stripPixels(tester);
      final widened = cropSize(tester, labeledThumbnail(8, 20)).width;

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();

      expect(viewer.index, 10);
      expect(pagerOf(tester).page, 10);
      await gesture.up();
      await tester.pump();
      await tester.pump();

      expect(stripPixels(tester), closeTo(start + 2 * _slot, 0.5));
      expect(viewer.index, 10);
      expect(cropSize(tester, labeledThumbnail(10, 20)).width, widened);
    });

    testWidgets('under right-to-left text the strip follows the mirrored '
        'pager', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 8,
        items: twenty,
        direction: TextDirection.rtl,
      );
      expect(
        tester.getCenter(labeledThumbnail(9, 20)).dx,
        lessThan(tester.getCenter(labeledThumbnail(8, 20)).dx),
      );

      final narrow = cropSize(tester, labeledThumbnail(10, 20)).width;
      final widened = cropSize(tester, labeledThumbnail(8, 20)).width;

      final gesture = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(16, 0));
        await tester.pump(_frame);
      }
      expect(
        cropSize(tester, labeledThumbnail(9, 20)).width,
        allOf(greaterThan(narrow), lessThan(widened)),
      );
      await gesture.moveBy(const Offset(60, 0));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(viewer.index, 9);
      expect(tester.getCenter(labeledThumbnail(9, 20)).dx, closeTo(200, 1));
      expect(cropSize(tester, labeledThumbnail(9, 20)).width, widened);
    });
  });

  group('a hundred items', () {
    List<MediaViewerItem> hundred(Set<int> loaded) => [
      for (var i = 0; i < 100; i++)
        MediaViewerItem.image(_Recorded(pictures[i % 4].image, i, loaded.add)),
    ];

    Rect stripRect(WidgetTester tester) =>
        tester.getRect(find.byType(MediaViewerStrip));

    Rect currentThumbnail(WidgetTester tester, int index) => tester.getRect(
      find.descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.bySemanticsLabel('Image ${index + 1} of 100'),
      ),
    );

    testWidgets('a deep start opens with the strip centred on its thumbnail '
        'and fetches no thumbnail of the head', (tester) async {
      final loaded = <int>{};
      await pumpViewer(tester, initialIndex: 50, items: () => hundred(loaded));

      expect(loaded.where((index) => index < 40), isEmpty);
      expect(
        currentThumbnail(tester, 50).center.dx,
        closeTo(stripRect(tester).center.dx, 1),
      );
      expect(
        tester.widgetList(find.byType(StratumInkWell)).length,
        lessThan(20),
      );
    });

    testWidgets('the strip stops at its end with the last thumbnail in view', (
      tester,
    ) async {
      await pumpViewer(tester, initialIndex: 99, items: () => hundred({}));

      final strip = stripRect(tester);
      final last = currentThumbnail(tester, 99);
      expect(last.right, lessThanOrEqualTo(strip.right));
      expect(last.left, greaterThanOrEqualTo(strip.left));
    });

    testWidgets('a rotation re-centres the strip on the current thumbnail', (
      tester,
    ) async {
      await pumpViewer(tester, initialIndex: 50, items: () => hundred({}));

      tester.view.physicalSize = const Size(800, 400);
      await tester.pumpAndSettle();

      expect(
        currentThumbnail(tester, 50).center.dx,
        closeTo(stripRect(tester).center.dx, 1),
      );
    });
  });

  group('the strip at its extremes', () {
    List<MediaViewerItem> items(int count) => [
      for (var i = 0; i < count; i++) MediaViewerItem.image(pictures[i % 4]),
    ];

    Offset thumbnailCenter(WidgetTester tester, int index, int count) =>
        tester.getCenter(
          find.descendant(
            of: find.byType(MediaViewerStrip),
            matching: find.bySemanticsLabel('Image ${index + 1} of $count'),
          ),
        );

    testWidgets('two items show both thumbnails, and a tap on the other moves '
        'to it', (tester) async {
      final viewer = await pumpViewer(tester, count: 2);

      expect(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(StratumInkWell),
        ),
        findsNWidgets(2),
      );
      await tester.tap(thumbnail(1));
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(pagerOf(tester).page, 1);
      expect(tester.getRect(pictureOf(1)).center.dx, 200);
      expect(sideButton('Next'), findsNothing);
    });

    testWidgets('five hundred items open deep with the strip centered, build '
        'a few thumbnails, and a far tap jumps to its item', (tester) async {
      final viewer = await pumpViewer(
        tester,
        initialIndex: 250,
        items: () => items(500),
      );

      expect(thumbnailCenter(tester, 250, 500).dx, closeTo(200, 1));
      expect(
        tester.widgetList(find.byType(StratumInkWell)).length,
        lessThan(20),
      );

      await tester.tap(labeledThumbnail(253, 500));
      await tester.pumpAndSettle();

      expect(viewer.index, 253);
      expect(pagerOf(tester).page, 253);
      expect(thumbnailCenter(tester, 253, 500).dx, closeTo(200, 1));
    });

    testWidgets(
      'every neighbor pair of thumbnails, the current one included, shows 6 px '
      'between its pictures',
      (tester) async {
        await pumpViewer(tester, initialIndex: 10, items: twenty);
        Rect pictureOfThumbnail(int index) => tester.getRect(
          find.descendant(
            of: labeledThumbnail(index, 20),
            matching: find.byType(ClipRRect),
          ),
        );

        final shown = [
          for (var index = 0; index < 20; index++)
            if (labeledThumbnail(index, 20).evaluate().isNotEmpty) index,
        ];
        expect(shown, contains(10));
        expect(shown.length, greaterThan(6));
        for (final index in shown.take(shown.length - 1)) {
          expect(
            pictureOfThumbnail(index + 1).left -
                pictureOfThumbnail(index).right,
            closeTo(6, 1e-6),
            reason: 'gap after thumbnail $index',
          );
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );

    for (final width in [320.0, 1440.0]) {
      testWidgets('in a window $width px wide the strip centers the current '
          'thumbnail, and a tap picks and centers another', (tester) async {
        final viewer = await pumpViewer(
          tester,
          initialIndex: 10,
          items: twenty,
        );
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpAndSettle();
        expect(thumbnailCenter(tester, 10, 20).dx, closeTo(width / 2, 1));

        await tester.tap(labeledThumbnail(12, 20));
        await tester.pumpAndSettle();

        expect(viewer.index, 12);
        expect(thumbnailCenter(tester, 12, 20).dx, closeTo(width / 2, 1));
      });
    }
  });

  group('zoom into detail', () {
    testWidgets('past 1x the item in view loads its picture at full detail, '
        'and drops it when it leaves', (tester) async {
      final loaded = <int>[];
      final viewer = await pumpViewer(
        tester,
        items: () => [
          MediaViewerItem.image(_Recorded(pictures[0].image, 0, loaded.add)),
          for (var i = 1; i < 4; i++) MediaViewerItem.image(pictures[i]),
        ],
      );
      final item = viewer.widget.items[0].picture!;
      final detail = ResizeImage(
        _guardedForViewer(item),
        width: (_window.width * 4).ceil(),
        height: (_window.height * 4).ceil(),
        policy: ResizeImagePolicy.fit,
      );
      Finder detailShown() => find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is ResizeImage &&
            (widget.image as ResizeImage).width == detail.width,
      );
      final key = await detail.obtainKey(ImageConfiguration.empty);
      final loadsAt1x = loaded.length;
      expect(imageCache.statusForKey(key).untracked, isTrue);
      expect(detailShown(), findsNothing);

      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();

      expect(loaded.length, loadsAt1x + 1);
      expect(imageCache.statusForKey(key).untracked, isFalse);
      expect(detailShown(), findsOneWidget);

      viewer.showItem(1);
      await tester.pumpAndSettle();
      expect(detailShown(), findsNothing);
    });
  });

  group('page by the arrow keys', () {
    testWidgets('at 1x the right arrow moves to the next item and the left '
        'arrow to the previous', (tester) async {
      final viewer = await pumpViewer(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(viewer.index, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(viewer.index, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(viewer.index, 0);
    });

    testWidgets('a held arrow key keeps the item in view with the pages and '
        'reaches one item per press', (tester) async {
      final viewer = await pumpViewer(tester);

      for (var press = 1; press <= 3; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 32));
        expect(viewer.index, greaterThanOrEqualTo(press - 1));
      }
      await tester.pumpAndSettle();

      expect(viewer.index, 3);
      expect(pagerOf(tester).page, 3);
    });

    testWidgets('under right-to-left text the left arrow moves to the next '
        'item', (tester) async {
      final viewer = await pumpViewer(tester, direction: TextDirection.rtl);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(viewer.index, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(viewer.index, 0);
    });

    testWidgets('a zoomed item takes the arrow keys as a pan and keeps its '
        'item', (tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
      viewer.zoom.zoomIn();
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      final before = viewer.zoom.transformation.value.getTranslation().x;

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(
        viewer.zoom.transformation.value.getTranslation().x,
        lessThan(before),
      );
    });
  });

  group('focus and a single item', () {
    testWidgets('Tab never stops on the pager itself', (tester) async {
      await pumpViewer(tester);

      bool onPager() {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null || focused.widget is FocusScope) return false;
        return find
            .descendant(
              of: find.byElementPredicate((element) => element == focused),
              matching: find.byType(PageView),
            )
            .evaluate()
            .isNotEmpty;
      }

      for (var i = 0; i < 9; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(onPager(), isFalse, reason: 'Tab press ${i + 1}');
      }
    });

    testWidgets('one item shows no side button and no strip, and no key or '
        'swipe pages', (tester) async {
      final viewer = await pumpViewer(tester, count: 1);

      expect(sideButton('Next'), findsNothing);
      expect(sideButton('Previous'), findsNothing);
      expect(find.byType(MediaViewerSideButtons), findsNothing);
      expect(find.byType(MediaViewerStrip), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await swipe(tester, -300);
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the thumbnail strip draws no scrollbar on desktop', (
    tester,
  ) async {
    await pumpViewer(tester, items: twenty);

    final strip = find.descendant(
      of: find.byType(MediaViewerStrip),
      matching: find.byType(Scrollable),
    );
    expect(
      tester.state<ScrollableState>(strip).position.maxScrollExtent,
      greaterThan(0),
    );
    expect(
      find.descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumScrollbar),
      ),
      findsNothing,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

/// A ready picture that reports its [index] to [onLoad] on each load.
class _Recorded extends ReadyPicture {
  new(super.image, this.index, this.onLoad);

  final int index;
  final void Function(int index) onLoad;

  @override
  ImageStreamCompleter loadImage(
    ReadyPicture key,
    ImageDecoderCallback decode,
  ) {
    onLoad(index);
    return super.loadImage(key, decode);
  }
}

/// A picture of one size on its first load and of [later] on every load after,
/// as a decode at a larger step of the size ladder rounds its sides.
class _Drifting extends ImageProvider<_Drifting> {
  new(this.first, this.later);

  final ui.Image first;
  final ui.Image later;
  int _loads = 0;

  @override
  Future<_Drifting> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_Drifting>(this);

  @override
  ImageStreamCompleter loadImage(_Drifting key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(
        SynchronousFuture<ImageInfo>(
          ImageInfo(image: (_loads++ == 0 ? first : later).clone()),
        ),
      );
}

/// [picture] guarded as the viewer guards it in [_window] at a pixel ratio of
/// 1: the guard with the zoom range's box.
ImageProvider _guardedForViewer(ImageProvider picture) =>
    MediaViewerGuardedImage(picture, maxAnimatedSize: _window * 4);

/// Whether [picture] was asked for at the size a page draws it in the
/// window: the decode a full picture takes, not a thumbnail's.
Future<bool> _isFullyDecoded(ImageProvider picture) async {
  final guarded = _guardedForViewer(picture);
  final covering = CoverResizeImage(guarded, box: _window, devicePixelRatio: 1);
  final key = await ResizeImage(
    guarded,
    width: covering.widthPx,
    height: covering.heightPx,
    policy: ResizeImagePolicy.fit,
  ).obtainKey(ImageConfiguration.empty);
  final status = imageCache.statusForKey(key);
  return status.pending || status.live || status.keepAlive;
}

/// Whether [picture] was asked for at a strip thumbnail's box.
Future<bool> _isThumbnailDecoded(ImageProvider picture) async {
  final key = await CoverResizeImage(
    _guardedForViewer(picture),
    box: const Size(2 * 42, 56),
    devicePixelRatio: 1,
  ).obtainKey(ImageConfiguration.empty);
  final status = imageCache.statusForKey(key);
  return status.pending || status.live || status.keepAlive;
}
