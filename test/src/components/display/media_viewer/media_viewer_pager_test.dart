import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_side_buttons.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _window = Size(400, 800);
const double _third = 400 / 3;

void main() {
  late List<ReadyPicture> pictures;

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
  }) async {
    tester.view.physicalSize = _window;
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
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.dark,
              highContrast: highContrast,
              child: child!,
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
    await tester.pumpAndSettle();
    return tester.state<MediaViewerState>(find.byType(MediaViewer));
  }

  Finder pictureOf(int index) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        (widget.image == pictures[index] ||
            (widget.image is ResizeImage &&
                (widget.image as ResizeImage).imageProvider ==
                    pictures[index])),
  );

  Finder sideButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  Finder thumbnail(int index) => find
      .descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumInkWell),
      )
      .at(index);

  PageController pagerOf(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!;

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

  group('hand the drag to the pager at a pan bound', () {
    Future<MediaViewerState> pumpZoomedAtLeftBound(WidgetTester tester) async {
      final viewer = await pumpViewer(tester, initialIndex: 1);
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

    test('a fast flick back after a drag forward settles on the page the '
        'drag started from', () {
      expect(
        MediaViewerPagePhysics.targetPage(
          start: 1,
          page: 1.5,
          velocity: -900,
          lastPage: 3,
        ),
        1,
      );
      expect(
        MediaViewerPagePhysics.targetPage(
          start: 1,
          page: 1.1,
          velocity: 900,
          lastPage: 3,
        ),
        2,
      );
    });
  });

  group('the pager controller', () {
    testWidgets('a new hand-off drag during a settle keeps the pager held '
        'until its own release', (tester) async {
      final pager = MediaViewerPagerController(initialPage: 1)
        ..useMotion(
          duration: const Duration(milliseconds: 200),
          curve: Curves.linear,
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
    testWidgets('a thumbnail tap moves to its item', (tester) async {
      final viewer = await pumpViewer(tester);
      expect(find.byType(MediaViewerStrip), findsOneWidget);

      await tester.tap(thumbnail(2));
      await tester.pumpAndSettle();

      expect(viewer.index, 2);
      expect(pictureOf(2), findsOneWidget);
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
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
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

    testWidgets('the current thumbnail shows a border and a larger size under '
        'high contrast', (tester) async {
      await pumpViewer(
        tester,
        initialIndex: 1,
        highContrast: StratumHighContrastMode.on,
      );

      final current = thumbnail(1);
      final other = thumbnail(0);
      expect(
        tester.getSize(current).shortestSide,
        greaterThan(tester.getSize(other).shortestSide),
      );
      bool hasBorder(Finder thumb) => tester
          .widgetList<DecoratedBox>(
            find.descendant(of: thumb, matching: find.byType(DecoratedBox)),
          )
          .any((box) {
            final decoration = box.decoration;
            return decoration is BoxDecoration && decoration.border != null;
          });
      expect(hasBorder(current), isTrue);
      expect(hasBorder(other), isFalse);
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
      final item = viewer.widget.items[0].picture;
      final detail = ResizeImage(
        item,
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
