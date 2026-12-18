import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _window = Size(390, 844);
const Size _thumbSize = Size(40, 40);
const Offset _thumbAAt = Offset(20, 100);
const Offset _thumbBAt = Offset(300, 600);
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
          final app = StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: child!,
          );
          return media == null
              ? app
              : MediaQuery(data: media(MediaQuery.of(context)), child: app);
        },
        home: home == null ? _Home(thumbs: thumbs) : home(),
      ),
    );
  }

  List<MediaViewerItem> items({String? tagOf0, String? tagOf1}) => [
    MediaViewerItem.image(pictures[0], heroTag: tagOf0),
    MediaViewerItem.image(pictures[1], heroTag: tagOf1),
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
    await tester.pump();
  }

  Finder pictureOf(int index) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        (widget.image == pictures[index] ||
            (widget.image is ResizeImage &&
                (widget.image as ResizeImage).imageProvider ==
                    pictures[index])),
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
    expect(chromeOpacity(tester), inExclusiveRange(0, 1));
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
        await pumpApp(
          tester,
          home: () => MediaViewer(items: items(), initialIndex: start),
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

      final flying = tester.getRect(pictureOf(0));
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

      final flying = tester.getRect(pictureOf(1));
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
        MediaViewerItem.image(flying, heroTag: 'a'),
        MediaViewerItem.image(pictures[1]),
      ]);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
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
        MediaViewerItem.image(shown, heroTag: 'a'),
        MediaViewerItem.image(pictures[1]),
      ]);
      await tester.pump(_midFlight);

      expect(SlowPicture.loads, 0);
      final flying = find.byWidgetPredicate(
        (widget) =>
            widget is RawImage &&
            (widget.image?.isCloneOf(pictures[0].image) ?? false),
      );
      expect(flying, findsOneWidget);
      expect(tester.getRect(flying).width, greaterThan(_thumbSize.width));

      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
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
        MediaViewerItem.image(shown, heroTag: 'a'),
        MediaViewerItem.image(pictures[1]),
      ]);
      await tester.pump(_midFlight);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight ~/ 2);

      expect(SlowPicture.loads, 0);
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
      expect(SlowPicture.loads, 0);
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

    testWidgets('the copy of the opener picture is released when the viewer '
        'closes', (tester) async {
      await pumpApp(
        tester,
        home: () => _PictureHome(
          picture: Image(image: pictures[0], fit: BoxFit.cover),
        ),
      );
      await tester.pump();
      await show(tester, items(tagOf0: 'a'));
      await tester.pumpAndSettle();
      final route =
          ModalRoute.of(tester.element(find.byType(MediaViewer)))!
              as MediaViewerRoute;
      final copy = route.openerPicture!;
      expect(copy.debugDisposed, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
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
      testWidgets('$name fades the viewer in and out', (tester) async {
        await pumpApp(tester);
        await show(tester, items(tagOf0: tag));
        await tester.pump(_midFlight);

        expect(tester.getRect(pictureOf(0)), Offset.zero & _window);
        expectFading(tester);

        await tester.pumpAndSettle();
        expect(groundAlpha(tester), 1);
        expect(chromeOpacity(tester), 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(_midFlight);
        expectClosing(tester, 0);
        expect(tester.getRect(pictureOf(0)), Offset.zero & _window);

        await tester.pumpAndSettle();
        expect(find.byType(MediaViewer), findsNothing);
      });
    }

    testWidgets('after paging, the viewer shrinks to the widget of the '
        'item in view', (tester) async {
      await pumpApp(tester);
      await show(tester, items(tagOf0: 'a', tagOf1: 'b'));
      await tester.pumpAndSettle();
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(_midFlight);

      // The flight carries the opener's own widget back.
      final flying = tester.getRect(find.byKey(const ValueKey('thumb b')));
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
        home: () => _Home(thumbs: thumbs, label: 'Page button'),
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

      expect(find.bySemanticsLabel('ตัวดูรูปและวิดีโอ'), findsOneWidget);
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
}

/// The app's home: a thumbnail for each tag in [thumbs], a focusable corner
/// widget, and the box the tests open the viewer from.
class _Home extends StatelessWidget {
  const new({required this.thumbs, this.label});

  final ValueListenable<Set<String>> thumbs;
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
              child: const Hero(
                tag: 'a',
                child: SizedBox.expand(key: ValueKey('thumb a')),
              ),
            ),
          if (tags.contains('b'))
            Positioned.fromRect(
              rect: _thumbBAt & _thumbSize,
              child: const Hero(
                tag: 'b',
                child: SizedBox.expand(key: ValueKey('thumb b')),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The app's home with one thumbnail tagged 'a' that draws [picture].
class _PictureHome extends StatelessWidget {
  const new({required this.picture});

  final Widget picture;

  @override
  Widget build(BuildContext context) => Material(
    child: Stack(
      key: _openerKey,
      children: [
        Positioned.fromRect(
          rect: _thumbAAt & _thumbSize,
          child: Hero(tag: 'a', child: picture),
        ),
      ],
    ),
  );
}

/// Tracks whether the open call has completed.
class _Run {
  bool closed = false;

  void start(Future<void> call) {
    closed = false;
    unawaited(call.then((_) => closed = true));
  }
}
