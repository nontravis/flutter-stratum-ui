import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/scroll_keys.dart';
import '../media/fake_picture.dart';
import 'load_reports.dart';
import 'viewer_route.dart';

const Size _window = Size(390, 844);
const Size _thumbSize = Size(40, 40);
const Offset _thumbAAt = Offset(20, 100);
const Offset _thumbBAt = Offset(300, 600);
const Rect _thumbARect = Rect.fromLTWH(20, 100, 40, 40);
const Duration _midFlight = Duration(milliseconds: 40);

final GlobalKey _openerKey = GlobalKey();
final FocusNode _openerFocus = FocusNode(debugLabel: 'opener');

void main() {
  late List<ReadyPicture> pictures;
  late ValueNotifier<Set<String>> thumbs;
  late _Run run;

  setUp(() {
    thumbs = ValueNotifier({'a', 'b'});
    run = _Run();
  });

  Future<void> makePictures(WidgetTester tester) async {
    final made = <ReadyPicture>[];
    await tester.runAsync(() async {
      for (var i = 0; i < 4; i++) {
        made.add(ReadyPicture(await createTestImage(width: 64, height: 48)));
      }
    });
    pictures = made;
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    MediaQueryData Function(MediaQueryData data)? media,
    Locale locale = const Locale('en'),
    ThemeMode mode = ThemeMode.light,
    Widget Function()? home,
    Future<void> Function()? before,
    bool hasHost = false,
  }) async {
    tester.view.physicalSize = _window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await makePictures(tester);
    await before?.call();
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final themed = StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: child!,
          );
          final app = hasHost ? StratumToastHost(child: themed) : themed;
          return media == null
              ? app
              : MediaQuery(data: media(MediaQuery.of(context)), child: app);
        },
        home: home == null
            ? _Home(thumbs: thumbs, picture: pictures[0].image)
            : home(),
      ),
    );
  }

  List<MediaViewerItem> items({String? tagOf0, String? tagOf1}) => [
    MediaViewerItem.image(pictures[0], tag: tagOf0),
    MediaViewerItem.image(pictures[1], tag: tagOf1),
    MediaViewerItem.video(pictures[2]),
    MediaViewerItem.image(pictures[3]),
  ];

  Future<void> show(
    WidgetTester tester,
    List<MediaViewerItem> list, {
    int initialIndex = 0,
    String? semanticLabel,
  }) async {
    final context = tester.element(find.byKey(_openerKey));
    run.start(
      showMediaViewer(
        context,
        items: list,
        initialIndex: initialIndex,
        semanticLabel: semanticLabel,
      ),
    );
    // The route's first frame, then the one that draws the flight.
    await tester.pump();
    await tester.pump();
  }

  /// Calls the open again; whether the call completed at once.
  Future<bool> reopen(WidgetTester tester) async {
    var isDone = false;
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: items(tagOf0: 'a'),
      ).then((_) => isDone = true),
    );
    await tester.pump();
    return isDone;
  }

  Future<void> closeByEsc(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    // The pop's first frame, then the one that draws the flight.
    await tester.pump();
    await tester.pump();
  }

  Finder pictureOf(int index) => find.byWidgetPredicate(
    (widget) => widget is Image && sourceOf(widget.image) == pictures[index],
  );

  Finder flightPicture() => find.descendant(
    of: find.byType(SharedElementFlightView),
    matching: find.byType(RawImage),
  );

  double groundAlpha(WidgetTester tester) => tester
      .widget<ContainerLayout>(
        find
            .descendant(
              of: find.byType(MediaViewer),
              matching: find.byType(ContainerLayout),
            )
            .first,
      )
      .style!
      .backgroundColor!
      .a;

  double chromeOpacity(WidgetTester tester) => tester
      .widget<Opacity>(
        find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.child is RepaintBoundary,
        ),
      )
      .opacity;

  double itemFade(WidgetTester tester, int index) => tester
      .widget<MediaViewerItemFade>(
        find.ancestor(
          of: pictureOf(index),
          matching: find.byType(MediaViewerItemFade),
        ),
      )
      .opacity
      .value;

  void expectNoPageLayer(WidgetTester tester) => expect(
    find.ancestor(
      of: find.byType(MediaViewerPager),
      matching: find.byWidgetPredicate(
        (widget) => switch (widget) {
          FadeTransition(:final opacity) => opacity.value < 1,
          Opacity(:final opacity) => opacity < 1,
          _ => false,
        },
      ),
    ),
    findsNothing,
  );

  void expectFading(WidgetTester tester) {
    expectNoPageLayer(tester);
    expect(groundAlpha(tester), inExclusiveRange(0, 1));
    expect(chromeOpacity(tester), lessThan(1));
  }

  void expectClosing(WidgetTester tester, int index) {
    expectFading(tester);
    expect(itemFade(tester, index), inExclusiveRange(0, 1));
  }

  group('open at the start item', () {
    testWidgets('the viewer opens at the start index on a black stage that '
        'fills the window, and the call completes when it closes', (
      tester,
    ) async {
      await pumpApp(tester);
      await show(tester, items(), initialIndex: 2);
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(pictureOf(2), findsOneWidget);
      expect(pictureOf(0), findsNothing);
      expect(tester.getSize(find.byType(MediaViewer)), _window);
      final stage = tester.widget<ContainerLayout>(
        find
            .descendant(
              of: find.byType(MediaViewer),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      expect(stage.style?.backgroundColor, const Color(0xFF000000));
      expect(run.closed, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
      expect(run.closed, isTrue);
    });

    testWidgets('the chrome draws in the dark theme though the app is '
        'light', (tester) async {
      await pumpApp(tester);
      await show(tester, items());
      await tester.pumpAndSettle();

      final inside = tester.element(pictureOf(0));
      expect(StratumTheme.of(inside).data, defaultThemeSet.dark);
      expect(
        StratumTheme.of(tester.element(find.byKey(_openerKey))).data,
        defaultThemeSet.light,
      );
    });

    for (final (start, shown) in [(99, 3), (-4, 0)]) {
      testWidgets('start index $start opens at the nearest valid index', (
        tester,
      ) async {
        await pumpApp(tester);
        Navigator.of(tester.element(find.byKey(_openerKey))).push(
          viewerRoute((_) => MediaViewer(items: items(), initialIndex: start)),
        );
        await tester.pumpAndSettle();

        expect(pictureOf(shown), findsOneWidget);
      });
    }

    testWidgets('a debug build fails an assertion for a start index outside '
        'the list', (tester) async {
      await pumpApp(tester);
      final context = tester.element(find.byKey(_openerKey));

      expect(
        () => showMediaViewer(context, items: items(), initialIndex: 4),
        throwsAssertionError,
      );
      expect(
        () => showMediaViewer(context, items: items(), initialIndex: -1),
        throwsAssertionError,
      );
    });
  });

  group('the clip inputs', () {
    testWidgets('the viewer gets the playback factory, the first clip flag, '
        'and the player words it was opened with', (tester) async {
      await pumpApp(tester);
      const factory = _UnusedFactory();
      const labels = MediaPlayerLabels(play: 'Start');
      run.start(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: items(),
          playbackFactory: factory,
          startFirstClip: true,
          playerLabels: labels,
        ),
      );
      await tester.pumpAndSettle();

      final viewer = tester.widget<MediaViewer>(find.byType(MediaViewer));
      expect(viewer.playbackFactory, same(factory));
      expect(viewer.startFirstClip, isTrue);
      expect(viewer.playerLabels, labels);
    });

    test('a viewer built on its own starts no clip unless it is asked to', () {
      expect(MediaViewer(items: items()).startFirstClip, isFalse);
    });

    testWidgets('a viewer opened with none of them has no factory and starts '
        'no clip', (tester) async {
      await pumpApp(tester);
      await show(tester, items());
      await tester.pumpAndSettle();

      final viewer = tester.widget<MediaViewer>(find.byType(MediaViewer));
      expect(viewer.playbackFactory, isNull);
      expect(viewer.startFirstClip, isFalse);
      expect(viewer.playerLabels, isNull);
    });
  });

  group('fill the window', () {
    testWidgets('the picture reaches every window edge while the controls '
        'stay inside the notch and bar insets', (tester) async {
      const bars = EdgeInsets.only(top: 44, bottom: 34);
      await pumpApp(
        tester,
        media: (data) => data.copyWith(
          padding: const EdgeInsets.only(top: 10),
          viewPadding: bars,
        ),
      );
      await show(tester, items());
      await tester.pumpAndSettle();

      expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
      expect(
        tester.getRect(find.byType(StratumBackButton)).center.dy - 20,
        greaterThanOrEqualTo(bars.top),
      );
      expect(
        tester.getRect(find.byType(MediaViewerStrip)).bottom,
        lessThanOrEqualTo(_window.height - bars.bottom),
      );
    });
  });

  group('fill the window insets', () {
    testWidgets(
      'with a 34 px bottom inset the strip and caption sit above it',
      (tester) async {
        await pumpApp(
          tester,
          media: (data) => data.copyWith(
            padding: const EdgeInsets.only(bottom: 34),
            viewPadding: const EdgeInsets.only(bottom: 34),
          ),
        );
        await show(tester, [
          MediaViewerItem.image(pictures[0], caption: 'A caption'),
          MediaViewerItem.image(pictures[1]),
        ]);
        await tester.pumpAndSettle();

        final limit = _window.height - 34;
        expect(
          tester.getRect(find.byType(MediaViewerStrip)).bottom,
          lessThanOrEqualTo(limit),
        );
        expect(
          tester.getRect(find.byType(MediaViewerCaption)).bottom,
          lessThanOrEqualTo(limit),
        );
      },
    );
  });

  group('enlarge from a thumbnail', () {
    testWidgets('the item enlarges from the widget that shares its tag', (
      tester,
    ) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      final flying = tester.getRect(flightPicture());
      expect(flying.width, greaterThan(_thumbSize.width));
      expect(flying.width, lessThan(_window.width));
      expect(flying.left, lessThan(_window.width / 2));

      await tester.pumpAndSettle();

      expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
    });

    testWidgets('opening at a later item enlarges from the widget that shares '
        'its tag, and the first item is not built', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a', tagOf1: 'b'), initialIndex: 1);
      await tester.pump(_midFlight);

      final flying = tester.getRect(flightPicture());
      expect(flying.width, greaterThan(_thumbSize.width));
      expect(flying.width, lessThan(_window.width));
      expect(flying.center.dx, greaterThan(_window.width / 2));
      expect(pictureOf(0), findsNothing);

      await tester.pumpAndSettle();

      expect(tester.getRect(pictureOf(1)), Offset.zero & _window);
    });

    testWidgets('the open flight loads the picture once, at the window '
        'size', (tester) async {
      await pumpApp(tester);
      final flying = SlowPicture(pictures[0].image);
      SlowPicture.loads = 0;
      await show(tester, [
        MediaViewerItem.image(flying, tag: 'a'),
        MediaViewerItem.image(pictures[1]),
      ]);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      // One load for the page, one for its strip thumbnail.
      expect(SlowPicture.loads, 2);
    });

    testWidgets('the open draws the picture the opener shows, loads nothing '
        'until it ends, then loads the page and its strip thumbnail', (
      tester,
    ) async {
      late SlowPicture shown;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          picture: Image(
            image: shown = SlowPicture(pictures[0].image),
            fit: BoxFit.cover,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      SlowPicture.loads = 0;

      await show(tester, [
        MediaViewerItem.image(shown, tag: 'a'),
        MediaViewerItem.image(pictures[1]),
      ]);
      await tester.pump(_midFlight);

      expect(SlowPicture.loads, 0);
      final flying = flightPicture();
      expect(flying, findsOneWidget);
      expect(
        tester.widget<RawImage>(flying).image!.isCloneOf(pictures[0].image),
        isTrue,
      );
      expect(tester.getRect(flying).width, greaterThan(_thumbSize.width));

      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(SlowPicture.loads, 2);
    });

    testWidgets('a close during the open loads neither the page nor its strip '
        'thumbnail', (tester) async {
      late SlowPicture shown;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          picture: Image(
            image: shown = SlowPicture(pictures[0].image),
            fit: BoxFit.cover,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      SlowPicture.loads = 0;

      await show(tester, [
        MediaViewerItem.image(shown, tag: 'a'),
        MediaViewerItem.image(pictures[1]),
      ]);
      await tester.pump(_midFlight);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight ~/ 2);

      expect(SlowPicture.loads, 0);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
      expect(SlowPicture.loads, 0);
    });

    testWidgets('the viewer paints nothing of its own under its flight', (
      tester,
    ) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      final element = find.descendant(
        of: find.byType(MediaViewer),
        matching: find.byType(SharedElement),
      );
      final fade = tester.widget<FadeTransition>(
        find.descendant(
          of: element,
          matching: find.byType(FadeTransition),
          matchRoot: true,
        ),
      );
      expect(fade.opacity.value, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('the open draws no fade layer over the picture, only the '
        'ground and the controls fade', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      expectFading(tester);
    });

    testWidgets('the open flies the picture that fills the opener widget, '
        'not a smaller one inside it', (tester) async {
      late ui.Image small;
      late ui.Image filling;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          picture: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                top: 0,
                width: 10,
                height: 10,
                child: RawImage(image: small),
              ),
              RawImage(image: filling, fit: BoxFit.cover),
            ],
          ),
        ),
        before: () async {
          small = (await tester.runAsync(
            () => createTestImage(width: 8, height: 8, cache: false),
          ))!;
          filling = (await tester.runAsync(
            () => createTestImage(width: 64, height: 48, cache: false),
          ))!;
        },
      );
      await tester.pump();

      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      bool flies(ui.Image image) => find
          .byWidgetPredicate(
            (widget) =>
                widget is RawImage &&
                (widget.image?.isCloneOf(image) ?? false) &&
                tester.getSize(find.byWidget(widget)).width > _thumbSize.width,
          )
          .evaluate()
          .isNotEmpty;
      expect(flies(filling), isTrue);
      expect(flies(small), isFalse);
      await tester.pumpAndSettle();
    });

    testWidgets('the copy of the opener picture is released when the open '
        'ends', (tester) async {
      await pumpApp(
        tester,
        home: () => _PictureHome(
          picture: Image(image: pictures[0], fit: BoxFit.cover),
        ),
      );
      await tester.pump();
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);
      final copy = tester
          .widget<SharedElementFlightView>(find.byType(SharedElementFlightView))
          .picture!;
      expect(copy.debugDisposed, isFalse);

      await tester.pumpAndSettle();

      expect(copy.debugDisposed, isTrue);
    });

    testWidgets('a close during the open eases the picture out from full '
        'strength and the ground from where it is', (tester) async {
      await pumpApp(tester);
      await show(tester, items());
      await tester.pump(_midFlight);
      final ground = groundAlpha(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(itemFade(tester, 0), greaterThan(0.99));
      expect(groundAlpha(tester), closeTo(ground, 0.01));
      expectNoPageLayer(tester);

      await tester.pump(_midFlight ~/ 2);
      expect(itemFade(tester, 0), inExclusiveRange(0, 0.95));
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    for (final (name, tag) in <(String, String?)>[
      ('no widget with the tag', 'missing'),
      ('no tag', null),
    ]) {
      testWidgets('$name: fades in with no thumbnail and fades its own '
          'picture out on close', (tester) async {
        await pumpApp(tester);
        await show(tester, items(tagOf0: tag));
        await tester.pump(_midFlight);

        expect(find.byType(SharedElementFlightView), findsNothing);
        expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
        expectFading(tester);

        await tester.pumpAndSettle();
        expect(groundAlpha(tester), 1);
        expect(chromeOpacity(tester), 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(_midFlight);
        expect(find.byType(SharedElementFlightView), findsNothing);
        expectClosing(tester, 0);
        expect(tester.getRect(pictureOf(0)), Offset.zero & _window);

        await tester.pumpAndSettle();
        expect(find.byType(MediaViewer), findsNothing);
      });
    }

    testWidgets('opens from a SharedElement thumbnail and returns to the '
        'closing item thumbnail', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a', tagOf1: 'b'));
      await tester.pump(_midFlight);

      final opening = tester.getRect(flightPicture());
      expect(opening.center.dx, lessThan(_window.width / 2));
      await tester.pumpAndSettle();
      expect(find.byType(SharedElementFlightView), findsNothing);

      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pump();
      await closeByEsc(tester);
      await tester.pump(_midFlight);

      final closing = tester.getRect(flightPicture());
      expect(closing.center.dx, greaterThan(_window.width / 2));
      await tester.pumpAndSettle();

      expect(run.closed, isTrue);
      expect(find.byType(SharedElementFlightView), findsNothing);
      expect(
        tester.getRect(find.byKey(const ValueKey('thumb b'))),
        _thumbBAt & _thumbSize,
      );
    });

    testWidgets('opens on the flight in the frame after the call and aims at '
        'the given picture size', (tester) async {
      late ui.Image thumbDecode;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          fit: BoxFit.cover,
          picture: RawImage(image: thumbDecode, fit: BoxFit.cover),
        ),
        before: () async {
          thumbDecode = (await tester.runAsync(
            () => createTestImage(width: 32, height: 24, cache: false),
          ))!;
        },
      );
      // A 2:1 picture the viewer has not decoded yet, in a 4:3 window slot.
      const pictureSize = Size(200, 100);
      run.start(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: [
            MediaViewerItem.image(
              PendingPicture(),
              tag: 'a',
              pictureSize: pictureSize,
            ),
          ],
        ),
      );
      await tester.pump();
      expect(find.byType(SharedElementFlightView), findsNothing);
      await tester.pump();

      expect(find.byType(SharedElementFlightView), findsOneWidget);
      final route =
          ModalRoute.of(
                tester.element(find.byType(MediaViewer, skipOffstage: false)),
              )!
              as MediaViewerRoute;
      await tester.pump(
        route.transitionDuration - const Duration(milliseconds: 2),
      );

      expect(
        _drawnRect(tester, flightPicture().first),
        rectMoreOrLessEquals(
          Rect.fromCenter(
            center: (Offset.zero & _window).center,
            width: _window.width,
            height: _window.width / 2,
          ),
          epsilon: 1,
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets("draws the opener's decoded picture on the open and the "
        "viewer's own decode on the close", (tester) async {
      late ui.Image thumbDecode;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          fit: BoxFit.cover,
          picture: RawImage(image: thumbDecode, fit: BoxFit.cover),
        ),
        before: () async {
          thumbDecode = (await tester.runAsync(
            () => createTestImage(width: 32, height: 24, cache: false),
          ))!;
        },
      );
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      var drawn = tester.widget<RawImage>(flightPicture().first).image!;
      expect(drawn.isCloneOf(thumbDecode), isTrue);
      expect(drawn.isCloneOf(pictures[0].image), isFalse);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      drawn = tester.widget<RawImage>(flightPicture().first).image!;
      expect(drawn.isCloneOf(pictures[0].image), isTrue);
      expect(drawn.isCloneOf(thumbDecode), isFalse);
      await tester.pumpAndSettle();
    });

    testWidgets('an opener that flies the destination alone lets the open draw '
        "the viewer's own picture", (tester) async {
      late ui.Image thumbDecode;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          fit: BoxFit.cover,
          flyDestinationAlone: true,
          picture: RawImage(image: thumbDecode, fit: BoxFit.cover),
        ),
        before: () async {
          thumbDecode = (await tester.runAsync(
            () => createTestImage(width: 32, height: 24, cache: false),
          ))!;
        },
      );
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      expect(
        find.descendant(
          of: find.byType(SharedElementFlightView),
          matching: pictureOf(0),
        ),
        findsWidgets,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('after paging, the viewer shrinks to the widget of the '
        'item in view', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a', tagOf1: 'b'));
      await tester.pumpAndSettle();
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pump();

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      final flying = tester.getRect(flightPicture());
      expect(flying.width, greaterThan(_thumbSize.width));
      expect(flying.width, lessThan(_window.width));
      expect(flying.center.dx, greaterThan(_window.width / 2));

      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('after the item in view is deleted, the viewer shrinks to the '
        'widget of the item that took its place', (tester) async {
      await pumpApp(tester, hasHost: true);
      final context = tester.element(find.byKey(_openerKey));
      run.start(
        showMediaViewer(
          context,
          items: items(tagOf0: 'a', tagOf1: 'b'),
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
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Delete',
        ),
      );
      await tester.pumpAndSettle();

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      final flying = tester.getRect(flightPicture());
      expect(flying.width, greaterThan(_thumbSize.width));
      expect(flying.width, lessThan(_window.width));
      expect(flying.center.dx, greaterThan(_window.width / 2));

      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('after paging to an item no widget shares, the viewer fades '
        'out', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a'));
      await tester.pumpAndSettle();
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight);

      expect(tester.getRect(pictureOf(1)), Offset.zero & _window);
      expectClosing(tester, 1);
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('closing after the opener dropped the thumbnail does not '
        'throw', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a'));
      await tester.pumpAndSettle();

      thumbs.value = {'b'};
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(MediaViewer), findsNothing);
      expect(run.closed, isTrue);
    });
  });

  group('morph the flight between the opener and the viewer', () {
    const radius = 8.0;
    const thumb = Rect.fromLTWH(20, 100, 40, 40);
    // pictures[0] is 64x48: it covers the 40 px thumbnail and fills the
    // window's width.
    final cover = Rect.fromCenter(
      center: thumb.center,
      width: 40 * 64 / 48,
      height: 40,
    );
    final contained = Rect.fromCenter(
      center: (Offset.zero & _window).center,
      width: _window.width,
      height: _window.width * 48 / 64,
    );
    late ui.Image thumbDecode;

    Future<void> pumpRounded(WidgetTester tester) => pumpApp(
      tester,
      home: () => _PictureHome(
        borderRadius: BorderRadius.circular(radius),
        fit: BoxFit.cover,
        picture: RawImage(image: thumbDecode, fit: BoxFit.cover),
      ),
      before: () async {
        thumbDecode = (await tester.runAsync(
          () => createTestImage(width: 32, height: 24, cache: false),
        ))!;
      },
    );

    Future<MediaViewerRoute> open(
      WidgetTester tester, {
      ImageProvider? picture,
    }) async {
      await show(tester, [
        MediaViewerItem.image(picture ?? pictures[0], tag: 'a'),
      ]);
      final viewer = find.byType(MediaViewer, skipOffstage: false);
      return ModalRoute.of(tester.element(viewer))! as MediaViewerRoute;
    }

    Finder flying() => flightPicture();

    Finder clipOf(Finder picture) =>
        find.ancestor(of: picture, matching: find.byType(ClipRRect)).first;

    double cornerOf(WidgetTester tester, Finder picture) => tester
        .widget<ClipRRect>(clipOf(picture))
        .borderRadius
        .resolve(TextDirection.ltr)
        .topLeft
        .x;

    testWidgets('the open starts from the opener look, its rect, cover crop, '
        'and corner radius, and ends on the contained picture with square '
        'corners', (tester) async {
      await pumpRounded(tester);
      final route = await open(tester);
      await tester.pump(const Duration(milliseconds: 1));

      expect(flying(), findsOneWidget);
      expect(
        _drawnRect(tester, flying()),
        rectMoreOrLessEquals(cover, epsilon: 1),
      );
      expect(
        tester.getRect(clipOf(flying())),
        rectMoreOrLessEquals(thumb, epsilon: 1),
      );
      expect(
        cornerOf(tester, flying()),
        moreOrLessEquals(radius, epsilon: 0.1),
      );

      await tester.pump(
        route.transitionDuration - const Duration(milliseconds: 2),
      );
      expect(
        _drawnRect(tester, flying()),
        rectMoreOrLessEquals(contained, epsilon: 1),
      );
      expect(cornerOf(tester, flying()), lessThan(0.1));
      await tester.pumpAndSettle();
    });

    testWidgets('the close starts from the contained picture, drawn from the '
        'viewer decode, and ends on the opener look', (tester) async {
      await pumpRounded(tester);
      final route = await open(tester);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      expect(flying(), findsOneWidget);
      expect(
        _drawnRect(tester, flying()),
        rectMoreOrLessEquals(contained, epsilon: 1),
      );
      final image = tester.widget<RawImage>(flying()).image!;
      expect(image.isCloneOf(pictures[0].image), isTrue);
      expect(image.isCloneOf(thumbDecode), isFalse);

      await tester.pump(
        route.reverseTransitionDuration - const Duration(milliseconds: 2),
      );
      expect(
        _drawnRect(tester, flying()),
        rectMoreOrLessEquals(cover, epsilon: 1),
      );
      expect(
        tester.getRect(clipOf(flying())),
        rectMoreOrLessEquals(thumb, epsilon: 1),
      );
      expect(
        cornerOf(tester, flying()),
        moreOrLessEquals(radius, epsilon: 0.1),
      );
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('a drag that closes starts the flight from where the drag '
        'left the picture', (tester) async {
      await pumpRounded(tester);
      await open(tester);
      await tester.pumpAndSettle();

      final gesture = await tester.startGesture(_window.center(Offset.zero));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 25));
        await tester.pump();
      }
      final dragged = _drawnRect(
        tester,
        find.descendant(of: pictureOf(0), matching: find.byType(RawImage)),
      );
      expect(dragged.top, greaterThan(contained.top + 100));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      expect(flying(), findsOneWidget);
      expect(
        _drawnRect(tester, flying()),
        rectMoreOrLessEquals(dragged, epsilon: 1),
      );
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    Future<void> pumpOpener(
      WidgetTester tester,
      Widget Function() picture, {
      Rect rect = thumb,
      BoxFit? fit,
    }) => pumpApp(
      tester,
      home: () => _PictureHome(picture: picture(), rect: rect, fit: fit),
      before: () async {
        thumbDecode = (await tester.runAsync(
          () => createTestImage(width: 32, height: 24, cache: false),
        ))!;
      },
    );

    testWidgets('a second open during the open opens nothing, completes at '
        'once, and leaves the first flight to land on its viewer', (
      tester,
    ) async {
      await pumpRounded(tester);
      await open(tester);
      await tester.pump(const Duration(milliseconds: 1));
      final first = tester
          .widget<SharedElementFlightView>(find.byType(SharedElementFlightView))
          .picture!;

      var isDone = false;
      unawaited(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: [MediaViewerItem.image(pictures[0], tag: 'a')],
        ).then((_) => isDone = true),
      );
      await tester.pump(const Duration(milliseconds: 1));

      expect(isDone, isTrue);
      expect(find.byType(MediaViewer, skipOffstage: false), findsOneWidget);
      expect(first.debugDisposed, isFalse);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(run.closed, isFalse);
    });

    testWidgets('an opener image with no fit flies from its scaled-down look '
        'and lands back on it', (tester) async {
      await pumpOpener(
        tester,
        () => RawImage(image: thumbDecode),
        fit: BoxFit.scaleDown,
      );
      final route = await open(tester);
      final scaledDown = Rect.fromCenter(
        center: thumb.center,
        width: 32,
        height: 24,
      );
      await tester.pump(const Duration(milliseconds: 1));

      expect(
        _drawnRect(tester, flightPicture()),
        rectMoreOrLessEquals(scaledDown, epsilon: 1),
      );
      await tester.pumpAndSettle();

      await closeByEsc(tester);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(
        route.reverseTransitionDuration - const Duration(milliseconds: 3),
      );
      expect(
        _drawnRect(tester, flightPicture()),
        rectMoreOrLessEquals(scaledDown, epsilon: 1),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('an opener of no size starts no flight, and the viewer fades '
        'in place with no error', (tester) async {
      await pumpOpener(
        tester,
        () => RawImage(image: thumbDecode, fit: BoxFit.cover),
        rect: Rect.fromCenter(center: thumb.center, width: 0, height: 0),
      );
      await open(tester);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 40));

      expect(tester.takeException(), isNull);
      expect(flying(), findsNothing);
      expect(find.byType(SharedElementFlightView), findsNothing);
      expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('an opener aligned to its start in a right-to-left app flies '
        'from its right-aligned crop', (tester) async {
      await pumpApp(
        tester,
        home: () => Directionality(
          textDirection: TextDirection.rtl,
          child: _PictureHome(
            fit: BoxFit.cover,
            alignment: AlignmentDirectional.centerStart,
            picture: RawImage(
              image: thumbDecode,
              fit: BoxFit.cover,
              alignment: AlignmentDirectional.centerStart,
            ),
          ),
        ),
        before: () async {
          thumbDecode = (await tester.runAsync(
            () => createTestImage(width: 32, height: 24, cache: false),
          ))!;
        },
      );
      await open(tester);
      await tester.pump(const Duration(milliseconds: 1));

      expect(
        _drawnRect(tester, flightPicture()),
        rectMoreOrLessEquals(
          Rect.fromLTRB(thumb.right - 40 * 32 / 24, 100, thumb.right, 140),
          epsilon: 1,
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('with no decoded picture yet the flight moves the viewer page '
        'from the opener rect to the window', (tester) async {
      await pumpOpener(
        tester,
        () => const ColoredBox(color: Color(0xFF808080)),
      );
      final route = await open(tester, picture: PendingPicture());
      Finder page() => find
          .descendant(
            of: find.byType(SharedElementFlightView),
            matching: find.byType(ClipRRect),
          )
          .first;
      await tester.pump(const Duration(milliseconds: 1));

      expect(
        tester
            .widgetList<RawImage>(
              find.descendant(
                of: find.byType(SharedElementFlightView),
                matching: find.byType(RawImage),
              ),
            )
            .where((image) => image.image != null),
        isEmpty,
      );
      expect(tester.getRect(page()), rectMoreOrLessEquals(thumb, epsilon: 1));

      await tester.pump(
        route.transitionDuration - const Duration(milliseconds: 2),
      );
      expect(
        tester.getRect(page()),
        rectMoreOrLessEquals(Offset.zero & _window, epsilon: 1),
      );
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('with the opener thumbnail still loading the flight draws the '
        "viewer's preview from the first frame", (tester) async {
      await pumpOpener(tester, () => Image(image: PendingPicture()));
      await show(tester, [
        MediaViewerItem.image(PendingPicture(), tag: 'a', preview: pictures[2]),
      ]);
      await tester.pump(const Duration(milliseconds: 1));

      final previews = find.descendant(
        of: find.byType(SharedElementFlightView),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RawImage &&
              (widget.image?.isCloneOf(pictures[2].image) ?? false),
        ),
      );
      expect(previews, findsOneWidget);
      await tester.pump(_midFlight);
      expect(previews, findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('with the viewer picture still pending the flight draws the '
        'opener picture from the opener rect to the window', (tester) async {
      await pumpApp(tester);
      final route = await open(tester, picture: PendingPicture());
      Finder clip() => find
          .descendant(
            of: find.byType(SharedElementFlightView),
            matching: find.byType(ClipRRect),
          )
          .first;
      await tester.pump(const Duration(milliseconds: 1));

      expect(
        tester
            .widget<RawImage>(flightPicture().first)
            .image!
            .isCloneOf(pictures[0].image),
        isTrue,
      );
      expect(tester.getRect(clip()), rectMoreOrLessEquals(thumb, epsilon: 1));

      await tester.pump(
        route.transitionDuration - const Duration(milliseconds: 2),
      );
      expect(
        tester.getRect(clip()),
        rectMoreOrLessEquals(Offset.zero & _window, epsilon: 1),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('a carried open never shows the preview between the opener '
        'picture and the full picture', (tester) async {
      late ui.Image preview;
      late ui.Image full;
      await pumpApp(
        tester,
        home: () => _PictureHome(
          borderRadius: BorderRadius.circular(8),
          fit: BoxFit.cover,
          picture: RawImage(image: thumbDecode, fit: BoxFit.cover),
        ),
        before: () async {
          await tester.runAsync(() async {
            thumbDecode = await createTestImage(
              width: 32,
              height: 24,
              cache: false,
            );
            preview = await createTestImage(
              width: 16,
              height: 12,
              cache: false,
            );
            full = await createTestImage(width: 128, height: 96, cache: false);
          });
        },
      );
      final pending = PendingPicture();
      await show(tester, [
        MediaViewerItem.image(
          pending,
          tag: 'a',
          preview: ReadyPicture(preview),
        ),
      ]);
      final route =
          ModalRoute.of(
                tester.element(find.byType(MediaViewer, skipOffstage: false)),
              )!
              as MediaViewerRoute;
      await tester.pump(
        route.transitionDuration + const Duration(milliseconds: 32),
      );
      expect(_previewShare(tester, preview, [thumbDecode, full]), 0);

      pending.arrive(full);
      // The preview sits in the tree under the opener's picture until the
      // full one lands, and leaves with it when it does.
      for (var elapsed = 0; elapsed < 600; elapsed += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        if (elapsed == 0) {
          expect(
            _opacityOver(
              find
                  .byWidgetPredicate(
                    (widget) =>
                        widget is RawImage &&
                        (widget.image?.isCloneOf(full) ?? false),
                  )
                  .evaluate()
                  .single,
            ),
            1,
            reason: 'a carried open shows the full picture in full on landing',
          );
        }
        expect(
          _previewShare(tester, preview, [thumbDecode, full]),
          lessThan(0.01),
          reason: 'the preview shows $elapsed ms after the full picture lands',
        );
      }
      await tester.pumpAndSettle();
    });

    testWidgets('a StratumImage opener flies from its own corner radius', (
      tester,
    ) async {
      await pumpOpener(
        tester,
        () => StratumImage(image: pictures[0], semanticLabel: 'opener'),
      );
      await tester.pump();
      final corner = tester
          .widget<ClipRRect>(
            find
                .descendant(
                  of: find.byType(StratumImage),
                  matching: find.byType(ClipRRect),
                )
                .first,
          )
          .borderRadius
          .resolve(TextDirection.ltr)
          .topLeft
          .x;
      expect(corner, greaterThan(0));

      await open(tester);
      await tester.pump(const Duration(milliseconds: 1));

      expect(
        cornerOf(tester, flightPicture()),
        moreOrLessEquals(corner, epsilon: 0.1),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('the open and the close move on a straight line', (
      tester,
    ) async {
      await pumpRounded(tester);
      final route = await open(tester);
      const tick = Duration(milliseconds: 16);

      Future<List<Offset>> centers(Duration length) async {
        final found = <Offset>[];
        for (var t = Duration.zero; t < length; t += tick) {
          await tester.pump(
            t == Duration.zero ? const Duration(milliseconds: 1) : tick,
          );
          found.add(_drawnRect(tester, flying()).center);
        }
        return found;
      }

      void expectOnChord(List<Offset> path, String when) {
        final from = thumb.center;
        final to = contained.center;
        final chord = to - from;
        for (final point in path) {
          final off = point - from;
          final distance =
              (chord.dx * off.dy - chord.dy * off.dx).abs() / chord.distance;
          expect(distance, lessThanOrEqualTo(1), reason: '$when at $point');
        }
      }

      expectOnChord(await centers(route.transitionDuration), 'open');
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expectOnChord(await centers(route.reverseTransitionDuration), 'close');
      await tester.pumpAndSettle();
    });
  });

  group('open from a chat attachment', () {
    testWidgets('a photo flies from StratumMediaAttachment into the viewer', (
      tester,
    ) async {
      await pumpApp(
        tester,
        home: () => Builder(
          builder: (context) => Align(
            key: _openerKey,
            child: SizedBox(
              width: 250,
              child: StratumMediaAttachment(
                media: [
                  StratumChatAttachmentMedia(
                    id: 'p0',
                    image: pictures[0],
                    aspectRatio: 4 / 3,
                    tag: 'a',
                  ),
                ],
                onMediaPressed: (_) => run.start(
                  showMediaViewer(context, items: items(tagOf0: 'a')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(StratumImage));
      // The route's first frame, then the one that draws the flight.
      await tester.pump();
      await tester.pump();
      await tester.pump(_midFlight);

      expect(flightPicture(), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(SharedElementFlightView), findsNothing);
      expect(pictureOf(0), findsOneWidget);
    });
  });

  group('ignore an open while a viewer flies', () {
    const tick = Duration(milliseconds: 16);
    final contained = Rect.fromCenter(
      center: (Offset.zero & _window).center,
      width: _window.width,
      height: _window.width * 48 / 64,
    );
    const sequences = [
      _Sequence('a close during the open', [_Open(), _Wait(0.5), _Close()]),
      _Sequence('a reopen during the close', [
        _Close(),
        _Wait(0.5),
        _Reopen(),
      ], isOpen: true),
    ];

    testWidgets('two opens in the same frame open one viewer, and the second '
        'completes at once', (tester) async {
      await pumpApp(tester);
      final context = tester.element(find.byKey(_openerKey));
      run.start(showMediaViewer(context, items: items(tagOf0: 'a')));
      var isDone = false;
      unawaited(
        showMediaViewer(
          context,
          items: items(tagOf0: 'a'),
        ).then((_) => isDone = true),
      );
      await tester.pump();

      expect(isDone, isTrue);
      expect(find.byType(MediaViewer, skipOffstage: false), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(run.closed, isFalse);
    });

    testWidgets('an open in the frame the route rests opens nothing while its '
        'flight still flies', (tester) async {
      await pumpApp(tester);
      run.start(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: items(tagOf0: 'a'),
        ),
      );
      await tester.pump();
      final route =
          ModalRoute.of(
                tester.element(find.byType(MediaViewer, skipOffstage: false)),
              )!
              as MediaViewerRoute;
      while (!route.animation!.isCompleted) {
        await tester.pump(tick);
      }
      // The flight's clock starts a frame after the route's.
      expect(find.byType(SharedElementFlightView), findsOneWidget);
      var isDone = await reopen(tester);
      expect(isDone, isTrue);
      expect(find.byType(MediaViewer), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsOneWidget);

      run.closed = false;
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      while (!route.animation!.isDismissed) {
        await tester.pump(tick);
      }
      expect(find.byType(SharedElementFlightView), findsOneWidget);
      isDone = await reopen(tester);
      expect(isDone, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsNothing);
      expect(run.closed, isTrue);
    });

    testWidgets('an open a frame after a close that began as the open ended '
        'opens nothing while the route reverses', (tester) async {
      await pumpApp(tester);
      run.start(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: items(tagOf0: 'a'),
        ),
      );
      await tester.pump();
      final route =
          ModalRoute.of(
                tester.element(find.byType(MediaViewer, skipOffstage: false)),
              )!
              as MediaViewerRoute;
      while (!route.animation!.isCompleted) {
        await tester.pump(tick);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      // The turned flight ends before the route's reverse does.
      while (find.byType(SharedElementFlightView).evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 1));
      }
      expect(route.animation!.status, AnimationStatus.reverse);

      final isDone = await reopen(tester);

      expect(isDone, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer, skipOffstage: false), findsNothing);
      expect(run.closed, isTrue);
    });

    Finder drawnImages(Finder of) => find.descendant(
      of: of,
      matching: find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image != null,
      ),
    );

    _Look look(WidgetTester tester) {
      final flight = find.byType(SharedElementFlightView);
      if (flight.evaluate().isNotEmpty) {
        final clip = tester.getRect(
          find.descendant(of: flight, matching: find.byType(ClipRRect)).first,
        );
        final images = drawnImages(flight);
        if (images.evaluate().isEmpty) return _Look('flight', clip, clip);
        // The eye sees the part of the picture the clip lets through.
        final picture = tester.getRect(images.first);
        return _Look('flight', clip.intersect(picture), picture);
      }
      final viewer = find.byType(MediaViewer);
      final element = find.descendant(
        of: viewer,
        matching: find.byType(SharedElement),
      );
      // The viewer's element paints nothing until its flight lands, and its
      // item paints nothing once the close has faded it out.
      final isViewerShown =
          viewer.evaluate().isNotEmpty &&
          tester
                  .widget<MediaViewerItemFade>(
                    find
                        .descendant(
                          of: viewer,
                          matching: find.byType(MediaViewerItemFade),
                        )
                        .first,
                  )
                  .opacity
                  .value >
              0 &&
          tester
                  .widget<FadeTransition>(
                    find
                        .descendant(
                          of: element.first,
                          matching: find.byType(FadeTransition),
                          matchRoot: true,
                        )
                        .first,
                  )
                  .opacity
                  .value >
              0;
      if (isViewerShown) {
        final images = drawnImages(viewer);
        final rect = images.evaluate().isEmpty
            ? tester.getRect(element.first)
            : _drawnRect(tester, images.last);
        return _Look('viewer', rect, rect);
      }
      final opener = drawnImages(find.byKey(_openerKey));
      return _Look(
        'opener',
        _thumbARect,
        opener.evaluate().isEmpty
            ? _thumbARect
            : _drawnRect(tester, opener.first),
      );
    }

    for (final thumb in _Thumb.values) {
      for (final sequence in sequences) {
        testWidgets('${sequence.name}: the flight moves each frame within its '
            'eased speed and lands on the opener, which can open again '
            '(opener decode ${thumb.name})', (tester) async {
          late ui.Image thumbDecode;
          await pumpApp(
            tester,
            home: () => _PictureHome(
              borderRadius: BorderRadius.circular(8),
              fit: BoxFit.cover,
              picture: thumb == _Thumb.none
                  ? const ColoredBox(color: Color(0xFF808080))
                  : RawImage(image: thumbDecode, fit: BoxFit.cover),
            ),
            before: () async {
              final isPortrait = thumb == _Thumb.portrait;
              thumbDecode = (await tester.runAsync(
                () => createTestImage(
                  width: isPortrait ? 24 : 32,
                  height: isPortrait ? 32 : 24,
                  cache: false,
                ),
              ))!;
            },
          );
          final picture = thumb == _Thumb.none
              ? PendingPicture()
              : pictures[0] as ImageProvider;
          List<MediaViewerItem> list() => [
            MediaViewerItem.image(picture, tag: 'a'),
          ];
          // The spinner of a picture on its way never settles.
          Future<void> land() async {
            if (thumb != _Thumb.none) {
              await tester.pumpAndSettle();
              return;
            }
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }

          MediaViewerRoute viewerRoute() =>
              ModalRoute.of(
                    tester.element(
                      find.byType(MediaViewer, skipOffstage: false),
                    ),
                  )!
                  as MediaViewerRoute;

          late MediaViewerRoute route;
          if (sequence.isOpen) {
            await show(tester, list());
            await land();
            route = viewerRoute();
          }
          final frames = [look(tester)];
          for (final step in sequence.steps) {
            switch (step) {
              case _Open():
                run.start(
                  showMediaViewer(
                    tester.element(find.byKey(_openerKey)),
                    items: list(),
                  ),
                );
                // The route's first frame, then the one that draws the
                // flight: each is a frame the eye sees.
                await tester.pump();
                route = viewerRoute();
                frames.add(look(tester));
                await tester.pump();
                frames.add(look(tester));
              case _Reopen():
                var isDone = false;
                unawaited(
                  showMediaViewer(
                    tester.element(find.byKey(_openerKey)),
                    items: list(),
                  ).then((_) => isDone = true),
                );
                await tester.pump();
                expect(isDone, isTrue);
                expect(
                  find.byType(MediaViewer, skipOffstage: false),
                  findsOneWidget,
                );
                expect(route.animation!.status, AnimationStatus.reverse);
                frames.add(look(tester));
              case _Close():
                await tester.sendKeyEvent(LogicalKeyboardKey.escape);
                await tester.pump();
                frames.add(look(tester));
              case _Wait(:final fraction):
                final count =
                    (route.transitionDuration * fraction).inMicroseconds /
                    tick.inMicroseconds;
                for (var i = 0; i < count.round(); i++) {
                  await tester.pump(tick);
                  frames.add(look(tester));
                }
            }
          }
          for (var i = 0; i < 60 && tester.binding.hasScheduledFrame; i++) {
            await tester.pump(tick);
            frames.add(look(tester));
          }
          await tester.pumpAndSettle();
          frames.add(look(tester));

          // The farthest edge travels from the thumbnail's bottom to the
          // viewer picture's bottom; easing peaks at pi/2 of the mean speed,
          // and the bound allows half again plus 2 px.
          final span = switch (thumb) {
            _Thumb.landscape => contained.bottom - _thumbARect.bottom,
            // The open lands on the portrait decode the viewer shows first.
            _Thumb.portrait =>
              _window.height / 2 +
                  _window.width * 4 / 3 / 2 -
                  _thumbARect.bottom,
            _Thumb.none => _window.height - _thumbARect.bottom,
          };
          final bound =
              1.5 *
                  math.pi /
                  2 *
                  span *
                  tick.inMicroseconds /
                  route.transitionDuration.inMicroseconds +
              2;
          for (var i = 1; i < frames.length; i++) {
            final step = frames[i].stepFrom(frames[i - 1]);
            final reason = 'frame $i: ${frames[i - 1]} -> ${frames[i]}';
            expect(step, lessThanOrEqualTo(bound), reason: reason);
            final isLanding =
                frames[i - 1].source == 'flight' &&
                frames[i].source != 'flight';
            if (!isLanding) continue;
            // Easing slows into the destination, so landing moves no more
            // than the flight's own last step.
            final lastStep = i >= 2 && frames[i - 2].source == 'flight'
                ? frames[i - 1].stepFrom(frames[i - 2])
                : 0.0;
            expect(
              step,
              lessThanOrEqualTo(lastStep + 1),
              reason: 'landing $reason',
            );
          }
          expect(frames.last.source, 'opener');
          expect(run.closed, isTrue);

          await show(tester, list());
          await land();
          expect(find.byType(MediaViewer), findsOneWidget);
          expect(viewerRoute().animation!.status, AnimationStatus.completed);
        });
      }
    }
  });

  group('close as long as it opens', () {
    testWidgets('the close lasts the open duration', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a'));
      await tester.pumpAndSettle();
      final route =
          ModalRoute.of(tester.element(find.byType(MediaViewer)))!
              as MediaViewerRoute;

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(route.transitionDuration * 0.9);

      expect(route.animation!.value, greaterThan(0));

      await tester.pump(
        route.transitionDuration * 0.1 + const Duration(milliseconds: 1),
      );
      expect(route.animation!.isDismissed, isTrue);
      await tester.pumpAndSettle();
    });
  });

  group('open nothing without items', () {
    testWidgets('a debug build fails an assertion for an empty list', (
      tester,
    ) async {
      await pumpApp(tester);
      final context = tester.element(find.byKey(_openerKey));

      expect(
        () => showMediaViewer(context, items: const []),
        throwsAssertionError,
      );
      expect(find.byType(MediaViewer), findsNothing);
    });
  });

  group('name the viewer as a modal', () {
    testWidgets('one modal route reads the built-in label, in the app '
        'language, and hides the page behind', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        home: () => _Home(
          thumbs: thumbs,
          picture: pictures[0].image,
          label: 'Page button',
        ),
      );
      await show(tester, items());
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Media viewer')),
        isSemantics(label: 'Media viewer', scopesRoute: true, namesRoute: true),
      );
      expect(find.semantics.byLabel('Page button'), findsNothing);
      handle.dispose();
    });

    testWidgets('the Thai app reads the Thai label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, locale: const Locale('th'));
      await show(tester, items());
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('ตัวดูรูป วิดีโอ และไฟล์'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the name the Developer passes replaces the built-in '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester);
      await show(tester, items(), semanticLabel: 'Holiday photos');
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Holiday photos')),
        isSemantics(
          label: 'Holiday photos',
          scopesRoute: true,
          namesRoute: true,
        ),
      );
      expect(find.bySemanticsLabel('Media viewer'), findsNothing);
      handle.dispose();
    });
  });

  group('pick the navigator', () {
    for (final (useRoot, name) in [
      (false, 'false opens the viewer on the nearest navigator'),
      (true, 'true, the default, opens the viewer on the root navigator'),
    ]) {
      testWidgets('useRootNavigator $name', (tester) async {
        final nestedKey = GlobalKey<NavigatorState>();
        final openerKey = GlobalKey();
        await pumpApp(
          tester,
          home: () => Navigator(
            key: nestedKey,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => SizedBox(key: openerKey),
            ),
          ),
        );
        final context = tester.element(find.byKey(openerKey));
        run.start(
          useRoot
              ? showMediaViewer(context, items: items())
              : showMediaViewer(
                  context,
                  items: items(),
                  useRootNavigator: false,
                ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(nestedKey),
            matching: find.byType(MediaViewer),
          ),
          useRoot ? findsNothing : findsOneWidget,
        );
        expect(find.byType(MediaViewer), findsOneWidget);
      });
    }

    testWidgets('a viewer closing on a nested navigator leaves the root '
        'navigator free to open one', (tester) async {
      final nestedKey = GlobalKey<NavigatorState>();
      final openerKey = GlobalKey();
      await pumpApp(
        tester,
        home: () => Navigator(
          key: nestedKey,
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => SizedBox(key: openerKey)),
        ),
      );
      final context = tester.element(find.byKey(openerKey));
      unawaited(
        showMediaViewer(context, items: items(), useRootNavigator: false),
      );
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byKey(nestedKey)).pop();
      await tester.pump();
      await tester.pump(_midFlight);

      run.start(showMediaViewer(context, items: items()));
      await tester.pump();

      expect(find.byType(MediaViewer, skipOffstage: false), findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(run.closed, isFalse);
    });
  });

  group('close by Esc', () {
    testWidgets('Esc closes the viewer and focus returns to the widget that '
        'had it before it opened', (tester) async {
      await pumpApp(tester);
      _openerFocus.requestFocus();
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, _openerFocus);

      await show(tester, items());
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, isNot(_openerFocus));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
      expect(run.closed, isTrue);
      expect(FocusManager.instance.primaryFocus, _openerFocus);
    });

    testWidgets('a second Esc while the viewer fades out leaves the opener '
        'page open', (tester) async {
      await pumpApp(tester);
      final home = tester.element(find.byKey(_openerKey));
      Navigator.of(home).push(
        MaterialPageRoute<void>(
          builder: (_) => const Center(child: Text('Opener page')),
        ),
      );
      await tester.pumpAndSettle();
      run.start(
        showMediaViewer(
          tester.element(find.text('Opener page')),
          items: items(),
        ),
      );
      await tester.pumpAndSettle();

      final inside = tester.element(pictureOf(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight);
      // The viewer is still mounted while it fades out; a second dismissal
      // reaches it, as a repeated key does while it still holds focus.
      Actions.invoke(inside, const DismissIntent());
      await tester.pumpAndSettle();

      expect(run.closed, isTrue);
      expect(find.text('Opener page'), findsOneWidget);
    });
  });

  group('the chrome trails the ground', () {
    Future<MediaViewerRoute> open(WidgetTester tester) async {
      await pumpApp(tester);
      await show(tester, items());
      await tester.pump();
      return ModalRoute.of(tester.element(find.byType(MediaViewer)))!
          as MediaViewerRoute;
    }

    testWidgets('on open the chrome stays hidden through the first half, '
        'fades in over the second, and is full at the end', (tester) async {
      final route = await open(tester);

      await tester.pump(route.transitionDuration * 0.5);
      expect(groundAlpha(tester), inExclusiveRange(0, 1));
      expect(chromeOpacity(tester), closeTo(0, 0.01));

      await tester.pump(route.transitionDuration * 0.25);
      expect(chromeOpacity(tester), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(groundAlpha(tester), 1);
      expect(chromeOpacity(tester), 1);
    });

    testWidgets('on close the chrome is gone past the half of the close while '
        'the ground is still above none', (tester) async {
      final route = await open(tester);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(route.reverseTransitionDuration * 0.6);

      expect(groundAlpha(tester), greaterThan(0));
      expect(chromeOpacity(tester), closeTo(0, 0.01));
      await tester.pumpAndSettle();
    });
  });

  group('the chrome trails the ground with motion reduced', () {
    testWidgets('on open the chrome stays hidden at the half while the ground '
        'is above none', (tester) async {
      await pumpApp(
        tester,
        media: (data) => data.copyWith(disableAnimations: true),
      );
      await show(tester, items());
      await tester.pump();
      final route =
          ModalRoute.of(tester.element(find.byType(MediaViewer)))!
              as MediaViewerRoute;

      await tester.pump(route.transitionDuration * 0.5);

      expect(groundAlpha(tester), inExclusiveRange(0, 1));
      expect(chromeOpacity(tester), closeTo(0, 0.01));
      await tester.pumpAndSettle();
    });
  });

  group('fly the file mark', () {
    MediaViewerItem song({String? tag}) => MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List(8), name: 'song.mp3'),
      tag: tag,
    );

    Finder flownMark() => find.descendant(
      of: find.byType(SharedElementFlightView),
      matching: find.byType(FileMark),
    );

    Rect pageMarkRect(WidgetTester tester) => tester.getRect(
      find.descendant(
        of: find.byType(MediaViewerPager),
        matching: find.byType(FileMark),
      ),
    );

    void expectFlying(WidgetTester tester, Rect from, Rect to) {
      final flying = tester.getRect(flownMark());
      expect(flying.width, greaterThan(from.width));
      expect(flying.width, lessThan(to.width));
    }

    testWidgets('a tagged file item with no cover flies its mark', (
      tester,
    ) async {
      await pumpApp(tester);
      await show(tester, [song(tag: 'a'), ...items()]);
      await tester.pump(_midFlight);

      final opening = tester.getRect(flownMark());
      expect(opening.height, greaterThan(_thumbSize.height));
      expect(opening.height, lessThan(120));
      expect(opening.center.dx, lessThan(_window.width / 2));

      await tester.pumpAndSettle();
      expect(flownMark(), findsNothing);
      final rest = pageMarkRect(tester);

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      expectFlying(tester, _thumbARect, rest);
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('a mark flown in a light app keeps its white tile', (
      tester,
    ) async {
      Color tileOf(Finder mark) => tester
          .widget<ContainerLayout>(
            find
                .descendant(of: mark, matching: find.byType(ContainerLayout))
                .first,
          )
          .style!
          .backgroundColor!;
      final onPage = find.descendant(
        of: find.byType(MediaViewerPager),
        matching: find.byType(FileMark),
      );
      await pumpApp(tester);
      await show(tester, [song(tag: 'a'), ...items()]);
      await tester.pump(_midFlight);

      final opening = tileOf(flownMark());
      await tester.pumpAndSettle();
      final resting = tileOf(onPage);
      expect(resting.computeLuminance(), 1);
      expect(opening, resting);

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      expect(tileOf(flownMark()), resting);
      await tester.pumpAndSettle();
    });

    testWidgets('a page swiped to whose picture was not flown shows the '
        "spinner, though the opener's screen draws its picture too", (
      tester,
    ) async {
      await pumpApp(tester);
      await show(tester, [
        MediaViewerItem.image(PendingPicture(), tag: 'a'),
        MediaViewerItem.image(PendingPicture(), tag: 'b'),
      ]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(StratumSpinner), findsNothing);

      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(StratumSpinner), findsOneWidget);
    });

    testWidgets('a page opened from its tagged picture shows no spinner while '
        'its own picture loads', (tester) async {
      await pumpApp(
        tester,
        home: () => _PictureHome(
          borderRadius: BorderRadius.zero,
          fit: BoxFit.cover,
          picture: RawImage(image: pictures[0].image, fit: BoxFit.cover),
        ),
      );
      await show(tester, [MediaViewerItem.image(PendingPicture(), tag: 'a')]);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(StratumSpinner), findsNothing);
      }
    });

    testWidgets('an image file that is ready before the route has opened keeps '
        'its preview until the picture has faded in over it', (tester) async {
      late Uint8List png;
      await pumpApp(
        tester,
        before: () async => png = (await tester.runAsync(() async {
          final data = await pictures[0].image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          return data!.buffer.asUint8List();
        }))!,
        home: () => _PictureHome(
          borderRadius: BorderRadius.zero,
          fit: BoxFit.cover,
          picture: RawImage(image: pictures[0].image, fit: BoxFit.cover),
        ),
      );
      await show(tester, [
        MediaViewerItem.file(
          MediaViewerFile.bytes(png, name: 'photo.png'),
          preview: pictures[2],
          tag: 'a',
        ),
      ]);
      Finder drawn(bool Function(ImageProvider source) isWanted) =>
          find.descendant(
            of: find.byType(MediaViewerPager),
            matching: drawnFrom(isWanted),
          );
      final preview = drawn((source) => source == pictures[2]);
      final picture = drawn((source) => source is HeldImage);

      await tester.pump();
      var both = 0;
      // The picture decodes off the test's clock.
      for (
        var i = 0;
        i < 30 || (i < 500 && preview.evaluate().isNotEmpty);
        i++
      ) {
        final hasPreview = preview.evaluate().isNotEmpty;
        final hasPicture = picture.evaluate().isNotEmpty;
        expect(hasPreview || hasPicture, isTrue, reason: 'frame $i');
        if (hasPreview && hasPicture) both++;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(both, greaterThan(1));
      expect(preview, findsNothing);
    });

    testWidgets('an untagged file item with no cover fades in and out', (
      tester,
    ) async {
      await pumpApp(tester);
      await show(tester, [song(), ...items()]);
      await tester.pump(_midFlight);

      expect(flownMark(), findsNothing);
      await tester.pumpAndSettle();
      await closeByEsc(tester);
      await tester.pump(_midFlight);
      expect(flownMark(), findsNothing);
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('reduced motion: a tagged file mark fades in place on the '
        'open and the close', (tester) async {
      await pumpApp(
        tester,
        media: (data) => data.copyWith(disableAnimations: true),
      );
      await show(tester, [song(tag: 'a'), ...items()]);
      final opening = pageMarkRect(tester);
      await tester.pumpAndSettle();
      expect(flownMark(), findsNothing);
      expect(pageMarkRect(tester), opening);

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      expect(flownMark(), findsNothing);
      expect(pageMarkRect(tester), opening);
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('after paging to a tagged file mark, the viewer shrinks the '
        'mark to its thumbnail', (tester) async {
      await pumpApp(tester);
      await show(tester, [...items(tagOf0: 'a'), song(tag: 'b')]);
      await tester.pumpAndSettle();
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(4);
      await tester.pumpAndSettle();

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      expect(flownMark(), findsOneWidget);
      expect(
        tester.getRect(flownMark()).center.dx,
        greaterThan(_window.width / 2),
      );
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('after paging away from a tagged file mark to an item no '
        'widget shares, the viewer fades out', (tester) async {
      await pumpApp(tester);
      await show(tester, [song(tag: 'a'), ...items()]);
      await tester.pumpAndSettle();
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pumpAndSettle();

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      expect(flownMark(), findsNothing);
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('after a file mark item is deleted, the viewer shrinks to the '
        'widget of the item that took its place', (tester) async {
      await pumpApp(tester, hasHost: true);
      run.start(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: [
            song(tag: 'a'),
            ...items(tagOf0: 'b'),
          ],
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
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Delete',
        ),
      );
      await tester.pumpAndSettle();

      await closeByEsc(tester);
      await tester.pump(_midFlight);

      expect(flownMark(), findsNothing);
      final flying = tester.getRect(flightPicture());
      expect(flying.center.dx, greaterThan(_window.width / 2));
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });
  });

  group('fly a file mark only while the page shows it', () {
    MediaViewerItem item(MediaViewerFile file) =>
        MediaViewerItem.file(file, tag: 'a');

    Finder flownMark() => find.descendant(
      of: find.byType(SharedElementFlightView),
      matching: find.byType(FileMark),
    );

    Finder markOnPage() => find.descendant(
      of: find.byType(MediaViewerPager),
      matching: find.byType(FileMark),
    );

    Finder cardMark() => find.descendant(
      of: find.byType(MediaViewerCannotPreview),
      matching: find.byType(FileMark),
    );

    MediaViewerFile text() => MediaViewerFile.bytes(
      Uint8List.fromList('hello'.codeUnits),
      name: 'notes.txt',
    );

    MediaViewerFile zip() =>
        MediaViewerFile.bytes(Uint8List(8), name: 'data.zip');

    double shownOpacity(Finder finder) {
      final element = finder.evaluate().single;
      var opacity = _opacityOver(element);
      element.visitAncestorElements((ancestor) {
        final widget = ancestor.widget;
        if (widget is MediaViewerItemFade) opacity *= widget.opacity.value;
        return true;
      });
      return opacity;
    }

    var png = Uint8List(0);
    Future<void> makePng(WidgetTester tester) => tester.runAsync(() async {
      final image = await createTestImage(width: 64, height: 48);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      png = data!.buffer.asUint8List();
    });

    /// Opens [file] from the thumbnail that shares its tag, checks the flight
    /// at its middle, then lets a picture decode off the test's clock.
    Future<void> openAndSettle(
      WidgetTester tester,
      MediaViewerFile file, {
      List<MediaViewerPreviewer> previewers = const [],
      required Matcher flies,
      VoidCallback? opening,
    }) async {
      run.start(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: [item(file), ...items()],
          previewers: previewers,
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(_midFlight);
      expect(flownMark(), flies, reason: 'open');
      opening?.call();
      // A picture decodes off the test's clock.
      final spinner = find.byType(StratumSpinner);
      for (var i = 0; i < 500; i++) {
        // Past the delay, a load still on its way shows the spinner.
        if (i > 5 && spinner.evaluate().isEmpty) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(flownMark(), findsNothing);
    }

    Future<void> closeAndSettle(
      WidgetTester tester, {
      required Matcher flies,
    }) async {
      await closeByEsc(tester);
      await tester.pump(_midFlight);
      expect(flownMark(), flies, reason: 'close');
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    }

    for (final entry in {
      'a text file': (text, const <MediaViewerPreviewer>[]),
      'a previewed PDF': (
        () => MediaViewerFile.bytes(Uint8List(8), name: 'report.pdf'),
        const <MediaViewerPreviewer>[_Previewer(draws: true)],
      ),
      'a picture file with no cover': (
        () => MediaViewerFile.bytes(png, name: 'photo.png'),
        const <MediaViewerPreviewer>[],
      ),
    }.entries) {
      testWidgets('${entry.key} flies no mark on the open or the close', (
        tester,
      ) async {
        final (file, previewers) = entry.value;
        await pumpApp(tester);
        await makePng(tester);

        await openAndSettle(
          tester,
          file(),
          previewers: previewers,
          flies: findsNothing,
        );
        expect(markOnPage(), findsNothing);
        await closeAndSettle(tester, flies: findsNothing);
      });
    }

    for (final entry in {
      'a ZIP': zip,
      'a PDF no previewer takes': () =>
          MediaViewerFile.bytes(Uint8List(8), name: 'report.pdf'),
      'a text file that is not UTF-8': () =>
          MediaViewerFile.bytes(Uint8List.fromList([0xFF]), name: 'notes.txt'),
    }.entries) {
      testWidgets('${entry.key} flies its mark to the mark of its card and '
          'back', (tester) async {
        await pumpApp(tester);

        await openAndSettle(
          tester,
          entry.value(),
          flies: findsOneWidget,
          // The flight hides the card's mark, so only the page's fade is read.
          opening: () => expect(
            tester
                .widget<MediaViewerItemFade>(
                  find.ancestor(
                    of: cardMark(),
                    matching: find.byType(MediaViewerItemFade),
                  ),
                )
                .opacity
                .value,
            1,
          ),
        );
        final rest = tester.getRect(cardMark());
        expect(_opacityOver(cardMark().evaluate().single), 1);

        await closeByEsc(tester);
        await tester.pump(_midFlight);

        final flying = tester.getRect(flownMark());
        expect(flying.height, greaterThan(rest.height * 0.5));
        expect(flying.center.dx, lessThan(rest.center.dx + 1));
        await tester.pumpAndSettle();
        expect(run.closed, isTrue);
      });
    }

    // Each is tried as content while the viewer opens, so the open has no mark
    // to fly to.
    for (final entry in {
      'a previewed PDF that does not draw': (
        () => MediaViewerFile.load(
          (_) => Future<Uint8List>.delayed(
            const Duration(milliseconds: 500),
            () => Uint8List(8),
          ),
          name: 'report.pdf',
        ),
        const <MediaViewerPreviewer>[_Previewer(draws: false)],
      ),
      'a picture file that does not draw': (
        () => MediaViewerFile.bytes(Uint8List(8), name: 'photo.png'),
        const <MediaViewerPreviewer>[],
      ),
    }.entries) {
      testFailedLoads('${entry.key} shows its card, whose mark shrinks to the '
          'source on the close', (tester) async {
        final (file, previewers) = entry.value;
        await pumpApp(tester);

        await openAndSettle(
          tester,
          file(),
          previewers: previewers,
          flies: findsNothing,
        );
        // The previewer's report of the file it gives up on.
        expect(
          tester.takeException(),
          previewers.isEmpty ? isNull : isStateError,
        );
        expect(cardMark(), findsOneWidget);
        expect(shownOpacity(cardMark()), 1);
        final rest = tester.getRect(cardMark());

        await closeByEsc(tester);
        await tester.pump(_midFlight);
        final flying = tester.getRect(flownMark());
        expect(flying.center.dx, lessThan(rest.center.dx));
        expect(flying.center.dy, lessThan(rest.center.dy));
        await tester.pumpAndSettle();
        expect(run.closed, isTrue);
      });
    }

    for (final entry in {
      'an untagged ZIP': null,
      'a ZIP whose tag no widget shares': 'zz',
    }.entries) {
      testWidgets('${entry.key} fades its card with the ground', (
        tester,
      ) async {
        await pumpApp(tester);
        await show(tester, [
          MediaViewerItem.file(zip(), tag: entry.value),
          ...items(),
        ]);
        await tester.pump(_midFlight);
        expect(shownOpacity(cardMark()), closeTo(groundAlpha(tester), 0.01));
        await tester.pumpAndSettle();
        expect(shownOpacity(cardMark()), 1);
      });
    }

    MediaViewerItem loadingItem({ImageProvider? preview}) =>
        MediaViewerItem.file(
          MediaViewerFile.load(
            (_) => Completer<Uint8List>().future,
            name: 'photo.png',
          ),
          preview: preview,
          tag: 'a',
        );

    testWidgets('a file that loads opens on the ground alone, then shows its '
        'spinner, which fades with the ground on the close', (tester) async {
      final handle = tester.ensureSemantics();
      final loading = find.bySemanticsLabel(RegExp('[Ll]oading'));
      final spinner = find.byType(StratumSpinner);
      await pumpApp(tester);
      await show(tester, [loadingItem(), ...items()]);
      await tester.pump(_midFlight);
      expect(flownMark(), findsNothing);
      expect(spinner, findsNothing);
      expect(loading, findsNothing);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(shownOpacity(spinner), 1);
      expect(loading, findsWidgets);

      await closeByEsc(tester);
      await tester.pump(_midFlight);
      expect(flownMark(), findsNothing);
      expect(groundAlpha(tester), inExclusiveRange(0, 1));
      expect(shownOpacity(spinner), closeTo(groundAlpha(tester), 0.01));
      handle.dispose();
    });

    testWidgets('a file that loads behind its preview flies no mark, and the '
        'preview fades with the ground on the open and the close', (
      tester,
    ) async {
      final preview = find.descendant(
        of: find.byType(MediaViewerPager),
        matching: drawnFrom((source) => source == pictures[2]),
      );
      await pumpApp(tester);
      await show(tester, [loadingItem(preview: pictures[2]), ...items()]);
      expect(shownOpacity(preview), 0);
      await tester.pump(_midFlight);
      expect(flownMark(), findsNothing);
      expect(groundAlpha(tester), inExclusiveRange(0, 1));
      expect(shownOpacity(preview), closeTo(groundAlpha(tester), 0.01));

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(shownOpacity(preview), 1);
      expect(markOnPage(), findsNothing);

      await closeByEsc(tester);
      await tester.pump(_midFlight);
      expect(flownMark(), findsNothing);
      expect(groundAlpha(tester), inExclusiveRange(0, 1));
      expect(shownOpacity(preview), closeTo(groundAlpha(tester), 0.01));
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });

    testWidgets('a file that loads with a preview that does not decode shows '
        'the spinner at the center and no mark', (tester) async {
      await pumpApp(tester);
      await show(tester, [loadingItem(preview: const BrokenPicture())]);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(markOnPage(), findsNothing);
      expect(shownOpacity(find.byType(StratumSpinner)), 1);
      expect(
        tester.getCenter(find.byType(StratumSpinner)),
        (Offset.zero & _window).center,
      );
    });

    testFailedLoads('a card that arrives in the middle of the open fades with '
        'the ground, since no mark flies to it', (tester) async {
      await pumpApp(tester);
      await show(tester, [
        item(
          MediaViewerFile.load(
            (_) => Future<Uint8List>.delayed(
              const Duration(milliseconds: 60),
              () => throw StateError('offline'),
            ),
            name: 'notes.txt',
          ),
        ),
        ...items(),
      ]);
      await tester.pump(_midFlight);
      await tester.pump(_midFlight);
      await tester.pump(const Duration(milliseconds: 20));
      expect(flownMark(), findsNothing);
      expect(shownOpacity(cardMark()), closeTo(groundAlpha(tester), 0.01));
      await tester.pumpAndSettle();
      expect(shownOpacity(cardMark()), 1);
    });

    testWidgets('a PDF from a loader flies to the mark of its card, and runs '
        'no loader', (tester) async {
      var calls = 0;
      await pumpApp(tester);
      await show(tester, [
        item(
          MediaViewerFile.load((_) {
            calls++;
            return Completer<Uint8List>().future;
          }, name: 'report.pdf'),
        ),
        ...items(),
      ]);
      final rest = tester.getRect(cardMark());
      await tester.pump(_midFlight);
      expect(flownMark(), findsOneWidget);
      expect(
        tester.getSize(flownMark()).height,
        lessThanOrEqualTo(math.max(rest.height, _thumbSize.height) + 1),
      );

      await tester.pumpAndSettle();
      expect(tester.getRect(cardMark()), rest);
      expect(calls, 0);
    });

    testWidgets('a file that loads shows the spinner at the center and no '
        'mark', (tester) async {
      final bytes = Completer<Uint8List>();
      await pumpApp(tester);
      await show(tester, [
        item(MediaViewerFile.load((_) => bytes.future, name: 'notes.txt')),
        ...items(),
      ]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(markOnPage(), findsNothing);
      expect(
        tester.getCenter(find.byType(StratumSpinner)),
        (Offset.zero & _window).center,
      );

      bytes.complete(Uint8List.fromList('hello'.codeUnits));
      await tester.pumpAndSettle();
      expect(find.text('hello'), findsOneWidget);
      expect(markOnPage(), findsNothing);
    });

    testFailedLoads('a file that fails to load shows its card at once, and a '
        'retry shows the spinner at the center', (tester) async {
      final loads = [Completer<Uint8List>(), Completer<Uint8List>()];
      var calls = 0;
      await pumpApp(tester);
      await show(tester, [
        item(
          MediaViewerFile.load((_) => loads[calls++].future, name: 'notes.txt'),
        ),
        ...items(),
      ]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      loads.first.completeError(StateError('offline'));
      await tester.idle();
      await tester.pump();
      expect(_opacityOver(cardMark().evaluate().single), 1);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 2);
      expect(markOnPage(), findsNothing);
      expect(
        tester.getCenter(find.byType(StratumSpinner)),
        (Offset.zero & _window).center,
      );
      loads.last.complete(Uint8List.fromList('hello'.codeUnits));
      await tester.pumpAndSettle();
      expect(find.text('hello'), findsOneWidget);
    });

    for (final name in ['photo.png', 'notes.txt']) {
      testWidgets('a tagged file item with a cover flies no mark and keeps '
          'its spinner at the center ($name)', (tester) async {
        final bytes = Completer<Uint8List>();
        await pumpApp(tester);
        await show(tester, [
          MediaViewerItem.file(
            MediaViewerFile.load((_) => bytes.future, name: name),
            cover: pictures[1],
            tag: 'a',
          ),
          ...items(),
        ]);
        await tester.pump(_midFlight);
        expect(flownMark(), findsNothing);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        expect(markOnPage(), findsNothing);
        expect(
          tester.getCenter(find.byType(StratumSpinner)),
          (Offset.zero & _window).center,
        );
      });
    }

    testWidgets('screen reader: a flown mark adds no node and no focus stop to '
        'the file page', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester);
      await show(tester, [item(zip()), ...items()]);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('ZIP')), findsNothing);
      final mark = markOnPage().evaluate().single;
      for (var press = 0; press < 12; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        var isInMark = false;
        FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
          ancestor,
        ) {
          isInMark = identical(ancestor, mark);
          return !isInMark;
        });
        expect(isInMark, isFalse);
      }
      handle.dispose();
    });

    testWidgets('reduced motion: a coverless ZIP flies no mark and its card '
        'fades with the viewer', (tester) async {
      await pumpApp(
        tester,
        media: (data) => data.copyWith(disableAnimations: true),
      );
      await openAndSettle(tester, zip(), flies: findsNothing);
      expect(cardMark(), findsOneWidget);
      await closeAndSettle(tester, flies: findsNothing);
    });
  });

  group('fade instead of enlarging', () {
    testWidgets('with motion reduced the viewer fades in and out in place '
        'of enlarging from and shrinking to a thumbnail', (tester) async {
      await pumpApp(
        tester,
        media: (data) => data.copyWith(disableAnimations: true),
      );
      await show(tester, items(tagOf0: 'a'));
      await tester.pump(_midFlight);

      expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
      expectFading(tester);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight);

      expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
      expectClosing(tester, 0);
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });
  });

  group('a viewer and a scrolling page', () {
    testWidgets('keyboard and focus: scroll keys in a viewer opened inside a '
        'scrolling page leave it still', (tester) async {
      await makePictures(tester);
      final page = pageController();
      final openerKey = GlobalKey();
      await pumpApp(
        tester,
        home: () => scrollingPage(
          page,
          Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => SizedBox(key: openerKey),
            ),
          ),
        ),
      );
      unawaited(
        showMediaViewer(
          tester.element(find.byKey(openerKey)),
          items: items(),
          useRootNavigator: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsOneWidget);

      await expectPageStill(tester, page);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}

/// The rect the picture of [image] draws in, by its fit inside its box.
Rect _drawnRect(WidgetTester tester, Finder image) {
  final widget = tester.widget<RawImage>(image);
  final picture = widget.image!;
  final box = tester.getRect(image);
  final fitted = applyBoxFit(
    widget.fit ?? BoxFit.scaleDown,
    Size(picture.width.toDouble(), picture.height.toDouble()),
    box.size,
  ).destination;
  return widget.alignment.resolve(TextDirection.ltr).inscribe(fitted, box);
}

bool _drawsPicture(Element element, ui.Image picture) =>
    (element.widget as RawImage).image?.isCloneOf(picture) ?? false;

/// The opacity the layers above [element] leave it, down to the product of
/// every [Opacity] and [FadeTransition] over it.
double _opacityOver(Element element) {
  var opacity = 1.0;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Opacity) opacity *= widget.opacity;
    if (widget is FadeTransition) opacity *= widget.opacity.value;
    return true;
  });
  return opacity;
}

/// How much of [preview] shows through the [covering] pictures drawn after it:
/// 1 when none covers it, 0 when they hide it whole.
double _previewShare(
  WidgetTester tester,
  ui.Image preview,
  List<ui.Image> covering,
) {
  final drawn = find.byType(RawImage).evaluate().toList();
  final at = drawn.indexWhere((element) => _drawsPicture(element, preview));
  if (at < 0) return 0;
  var share = 1.0;
  for (final above in drawn.skip(at + 1)) {
    if (covering.any((picture) => _drawsPicture(above, picture))) {
      share *= 1 - _opacityOver(above);
    }
  }
  return share;
}

/// Draws one blank page, or gives up on the file.
class _Previewer extends MediaViewerPreviewer {
  const new({required this.draws});

  final bool draws;

  @override
  bool canPreview(MediaViewerPreviewKind kind) => true;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) => draws
      ? request.pages(
          count: 1,
          aspectRatioOf: (_) => 1,
          pageBuilder: (_, _) => const ColoredBox(color: Color(0xFFFFFFFF)),
        )
      : request.cannotPreview(StateError('not drawn'));
}

/// The app's home: a thumbnail for each tag in [thumbs], a focusable corner
/// widget, and the box the tests open the viewer from.
class _Home extends StatelessWidget {
  const new({required this.thumbs, required this.picture, this.label});

  final ValueListenable<Set<String>> thumbs;

  /// The decode each thumbnail draws.
  final ui.Image picture;
  final String? label;

  @override
  Widget build(BuildContext context) => Material(
    child: ValueListenableBuilder<Set<String>>(
      valueListenable: thumbs,
      builder: (context, tags, _) => Stack(
        key: _openerKey,
        children: [
          Focus(
            focusNode: _openerFocus,
            child: Semantics(
              label: label,
              child: const SizedBox(width: 10, height: 10),
            ),
          ),
          if (tags.contains('a'))
            Positioned.fromRect(
              rect: _thumbAAt & _thumbSize,
              child: SharedElement(
                tag: 'a',
                borderRadius: BorderRadius.zero,
                fit: BoxFit.cover,
                child: RawImage(
                  key: const ValueKey('thumb a'),
                  image: picture,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          if (tags.contains('b'))
            Positioned.fromRect(
              rect: _thumbBAt & _thumbSize,
              child: SharedElement(
                tag: 'b',
                borderRadius: BorderRadius.zero,
                fit: BoxFit.cover,
                child: RawImage(
                  key: const ValueKey('thumb b'),
                  image: picture,
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The app's home with one thumbnail tagged 'a' that draws [picture].
class _PictureHome extends StatelessWidget {
  const new({
    required this.picture,
    this.rect = _thumbARect,
    this.borderRadius,
    this.fit,
    this.alignment,
    this.flyDestinationAlone = false,
  });

  final Widget picture;

  /// Whether the thumbnail's flights draw only the viewer's own child.
  final bool flyDestinationAlone;

  /// Where the thumbnail sits.
  final Rect rect;

  /// The corners, the crop, and the alignment the flight starts from; null
  /// leaves them to a Stratum picture component in [picture].
  final BorderRadius? borderRadius;
  final BoxFit? fit;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) => Material(
    child: Stack(
      key: _openerKey,
      children: [
        Positioned.fromRect(
          rect: rect,
          child: SharedElement(
            tag: 'a',
            borderRadius: borderRadius,
            fit: fit,
            alignment: alignment,
            flyDestinationAlone: flyDestinationAlone,
            child: picture,
          ),
        ),
      ],
    ),
  );
}

/// The opener's own decode beside the viewer's 4:3 picture: the same aspect,
/// portrait, or none.
enum _Thumb { landscape, portrait, none }

/// One step of a run of opens and closes.
sealed class _Step {
  const new();
}

/// Opens the viewer from the opener.
class _Open extends _Step {
  const new();
}

/// Opens the viewer again while one flies, which opens nothing.
class _Reopen extends _Step {
  const new();
}

/// Closes the viewer by Esc.
class _Close extends _Step {
  const new();
}

/// Steps frame by frame through [fraction] of the transition.
class _Wait extends _Step {
  const new(this.fraction);

  final double fraction;
}

/// A named run of [steps]; [isOpen] starts it on a viewer that has opened.
class _Sequence {
  const new(this.name, this.steps, {this.isOpen = false});

  final String name;
  final List<_Step> steps;
  final bool isOpen;
}

/// What the eye sees on one frame: where the clip and the whole picture sit,
/// and which of the flight, the viewer, or the opener draws them.
class _Look {
  const new(this.source, this.clip, this.picture);

  final String source;
  final Rect clip;
  final Rect picture;

  /// The farthest any edge of the clip or the picture moved from [other].
  double stepFrom(_Look other) => [
    (clip.left - other.clip.left).abs(),
    (clip.top - other.clip.top).abs(),
    (clip.right - other.clip.right).abs(),
    (clip.bottom - other.clip.bottom).abs(),
    (picture.left - other.picture.left).abs(),
    (picture.top - other.picture.top).abs(),
    (picture.right - other.picture.right).abs(),
    (picture.bottom - other.picture.bottom).abs(),
  ].reduce(math.max);

  @override
  String toString() => '$source clip $clip picture $picture';
}

/// A factory that the viewer only holds, so it makes no controller.
class _UnusedFactory implements MediaPlaybackFactory {
  const new();

  @override
  MediaPlaybackController createAudio(MediaSource source) =>
      throw UnimplementedError();

  @override
  VideoPlaybackController createVideo(MediaSource source) =>
      throw UnimplementedError();
}

/// Tracks whether the open call has completed.
class _Run {
  bool closed = false;

  void start(Future<void> call) {
    closed = false;
    unawaited(call.then((_) => closed = true));
  }
}
