import 'dart:async';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, SystemChannels;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style_scope.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart'
    show argumentsOf, lastMode, lastOverlays;
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'viewer_route.dart';

const Size _tablet = Size(800, 844);
const Offset _itemSpot = Offset(195, 422);
final GlobalKey _openerKey = GlobalKey();
final ValueNotifier<bool> _screenReader = ValueNotifier(false);

void main() {
  Future<MediaViewerState> open(
    WidgetTester tester, {
    bool hasScreenReader = false,
    bool reduceMotion = false,
    List<MediaViewerAction> actions = const [],
    int initialIndex = 0,
    TargetPlatform? platform,
    SystemStyle? outerStyle,
    double topPadding = 0,
    bool isChromeInitiallyShown = true,
  }) async {
    if (platform != null) {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
    }
    _screenReader.value = hasScreenReader;
    tester.view.physicalSize = _tablet;
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = FakeViewPadding(top: topPadding);
    addTearDown(tester.view.reset);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => ValueListenableBuilder<bool>(
          valueListenable: _screenReader,
          builder: (context, hasReader, _) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              accessibleNavigation: hasReader,
              disableAnimations: reduceMotion,
            ),
            child: StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: outerStyle == null
                  ? child!
                  : SystemStyleScope(style: outerStyle, child: child!),
            ),
          ),
        ),
        home: isChromeInitiallyShown ? SizedBox(key: _openerKey) : null,
        onGenerateRoute: isChromeInitiallyShown
            ? null
            : (_) => viewerRoute(
                (_) => MediaViewer(
                  items: [
                    for (var i = 0; i < 3; i++) MediaViewerItem.image(picture),
                  ],
                  initialIndex: initialIndex,
                  isChromeInitiallyShown: false,
                ),
              ),
      ),
    );
    if (!isChromeInitiallyShown) {
      await tester.pumpAndSettle();
      return tester.state<MediaViewerState>(find.byType(MediaViewer));
    }
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: [for (var i = 0; i < 3; i++) MediaViewerItem.image(picture)],
        initialIndex: initialIndex,
        actions: actions,
      ),
    );
    await tester.pumpAndSettle();
    return tester.state<MediaViewerState>(find.byType(MediaViewer));
  }

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  Finder thumbnail(int index) => find
      .descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumInkWell),
      )
      .at(index);

  Finder fade() => find.descendant(
    of: find.byType(MediaViewerChromeFade),
    matching: find.byType(FadeTransition),
  );

  double shownFraction(WidgetTester tester) =>
      tester.widgetList<FadeTransition>(fade()).first.opacity.value;

  bool isShown(WidgetTester tester) => shownFraction(tester) == 1;

  Future<void> tapItem(WidgetTester tester) async {
    await tester.tapAt(_itemSpot);
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
  }

  Future<void> pressTab(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }

  bool holdsFocus(Finder finder) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    return find
        .descendant(
          of: finder,
          matching: find.byElementPredicate((e) => identical(e, focused)),
        )
        .evaluate()
        .isNotEmpty;
  }

  group('a tap on the item', () {
    testWidgets('hides the chrome when it shows and shows it when hidden', (
      tester,
    ) async {
      await open(tester);
      expect(isShown(tester), isTrue);

      await tapItem(tester);
      expect(isShown(tester), isFalse);

      await tapItem(tester);
      expect(isShown(tester), isTrue);
    });

    testWidgets('leaves the chrome shown while a screen reader runs', (
      tester,
    ) async {
      await open(tester, hasScreenReader: true);

      await tapItem(tester);

      expect(isShown(tester), isTrue);
    });

    testWidgets('a double tap leaves the chrome as it was and still zooms', (
      tester,
    ) async {
      final viewer = await open(tester);

      await tester.tapAt(_itemSpot);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout * 2);
      await tester.pumpAndSettle();

      expect(viewer.zoom.scale, greaterThan(1));
      expect(isShown(tester), isTrue);

      await tapItem(tester);
      expect(isShown(tester), isFalse);
      final scale = viewer.zoom.scale;
      await tester.tapAt(_itemSpot);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout * 2);
      await tester.pumpAndSettle();

      expect(viewer.zoom.scale, isNot(scale));
      expect(isShown(tester), isFalse);
    });

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('a double tap whose second press is held past the window '
          'leaves the chrome as it was and still zooms with a $kind', (
        tester,
      ) async {
        final viewer = await open(tester);

        await tester.tapAt(_itemSpot, kind: kind);
        await tester.pump(const Duration(milliseconds: 120));
        final second = await tester.startGesture(_itemSpot, kind: kind);
        await tester.pump(const Duration(milliseconds: 200));
        await second.up();
        await tester.pump(kDoubleTapTimeout * 2);
        await tester.pumpAndSettle();

        expect(viewer.zoom.scale, greaterThan(1));
        expect(isShown(tester), isTrue);
      });
    }

    testWidgets('a second press that drags away after a tap still toggles the '
        'chrome once', (tester) async {
      await open(tester);

      await tester.tapAt(_itemSpot);
      await tester.pump(const Duration(milliseconds: 120));
      final second = await tester.startGesture(_itemSpot);
      await tester.pump(const Duration(milliseconds: 200));
      await second.moveBy(const Offset(0, 40));
      await second.up();
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 50));

      expect(isShown(tester), isFalse);
      await tester.pump(kDoubleTapTimeout * 2);
      await tester.pumpAndSettle();
      expect(isShown(tester), isFalse);
    });

    testWidgets('two taps apart from each other toggle the chrome twice', (
      tester,
    ) async {
      await open(tester, reduceMotion: true);

      await tester.tapAt(const Offset(60, 300));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(const Offset(330, 600));
      await tester.pump(const Duration(milliseconds: 270));
      expect(isShown(tester), isFalse);

      await tester.pump(const Duration(milliseconds: 100));
      expect(isShown(tester), isTrue);
    });

    testWidgets('toggles by the double-tap window counted from the press, so '
        'a press adds no wait', (tester) async {
      await open(tester, reduceMotion: true);

      final press = await tester.startGesture(_itemSpot);
      await tester.pump(const Duration(milliseconds: 150));
      await press.up();
      await tester.pump(const Duration(milliseconds: 149));
      expect(isShown(tester), isTrue);

      await tester.pump(const Duration(milliseconds: 2));
      expect(isShown(tester), isFalse);
    });

    testWidgets('toggles at release when the press outlasts the double-tap '
        'window', (tester) async {
      await open(tester, reduceMotion: true);

      final press = await tester.startGesture(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 100));
      expect(isShown(tester), isTrue);
      await press.up();
      await tester.pump(const Duration(milliseconds: 1));

      expect(isShown(tester), isFalse);
    });

    testWidgets('a double tap whose first press is long leaves the chrome as '
        'it was and still zooms', (tester) async {
      final viewer = await open(tester);

      final first = await tester.startGesture(_itemSpot);
      await tester.pump(const Duration(milliseconds: 100));
      await first.up();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout * 2);
      await tester.pumpAndSettle();

      expect(viewer.zoom.scale, greaterThan(1));
      expect(isShown(tester), isTrue);
    });

    testWidgets('a second tap after the window of a long first press is a '
        'tap of its own: each toggles once and nothing zooms', (tester) async {
      final viewer = await open(tester, reduceMotion: true);

      final first = await tester.startGesture(_itemSpot);
      await tester.pump(const Duration(milliseconds: 200));
      await first.up();
      await tester.pump(const Duration(milliseconds: 150));
      expect(isShown(tester), isFalse);

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));

      expect(isShown(tester), isTrue);
      expect(viewer.zoom.scale, 1);
    });

    testWidgets('leaves the chrome shown while a screen reader runs, whatever '
        'the press length', (tester) async {
      await open(tester, hasScreenReader: true, reduceMotion: true);

      final press = await tester.startGesture(_itemSpot);
      await tester.pump(const Duration(milliseconds: 150));
      await press.up();
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));

      expect(isShown(tester), isTrue);
    });

    testWidgets('a lone press that drags leaves the chrome as it was across '
        'the window', (tester) async {
      await open(tester);

      final press = await tester.startGesture(_itemSpot);
      await tester.pump(const Duration(milliseconds: 100));
      await press.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 100));
      await press.up();
      await tester.pump(kDoubleTapTimeout * 2);
      await tester.pumpAndSettle();

      expect(isShown(tester), isTrue);
    });

    testWidgets('adds no Tab stop and no button node to the item', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, initialIndex: 1);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Image 2 of 3').first),
        matchesSemantics(label: 'Image 2 of 3', isImage: true),
      );
      final surfaces = tester.widgetList<StratumInkWell>(
        find.descendant(
          of: find.byType(MediaViewerPage),
          matching: find.byType(StratumInkWell),
        ),
      );
      expect(surfaces, isNotEmpty);
      expect(surfaces.every((surface) => !surface.canRequestFocus), isTrue);
      semantics.dispose();
    });

    testWidgets('a hidden control still reads to a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      await tapItem(tester);
      expect(isShown(tester), isFalse);

      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Close'))
            .getSemanticsData()
            .label,
        'Close',
      );
      semantics.dispose();
    });

    testWidgets('a screen reader turning on shows a hidden chrome', (
      tester,
    ) async {
      await open(tester);
      await tapItem(tester);
      expect(isShown(tester), isFalse);

      _screenReader.value = true;
      await tester.pumpAndSettle();

      expect(isShown(tester), isTrue);
    });

    testWidgets('a hidden control takes no tap', (tester) async {
      final viewer = await open(tester, platform: TargetPlatform.macOS);
      await tapItem(tester);
      final zoomIn = tester.getCenter(iconButton('Zoom in'));

      await tester.tapAt(zoomIn);
      await tester.pump(kDoubleTapTimeout * 2);

      expect(viewer.zoom.scale, 1);
    });
  });

  group('the tap timers', () {
    testWidgets('a tap takes the window of its own pointer, not of a press '
        'that came after it', (tester) async {
      final chrome = MediaViewerChromeVisibility();
      addTearDown(chrome.dispose);

      chrome.pointerDown(1, const Offset(100, 100));
      await tester.pump(const Duration(milliseconds: 200));
      chrome
        ..pointerDown(2, const Offset(600, 600))
        ..pointerReleased(1)
        ..tap();
      await tester.pump(const Duration(milliseconds: 101));

      expect(chrome.isShown, isFalse);
    });

    testWidgets('a window still open at dispose runs no toggle after it', (
      tester,
    ) async {
      MediaViewerChromeVisibility()
        ..pointerDown(1, _itemSpot)
        ..pointerReleased(1)
        ..tap()
        ..dispose();
      await tester.pump(kDoubleTapTimeout * 2);

      expect(tester.takeException(), isNull);
    });

    testWidgets('a toggle waiting for release runs none after dispose', (
      tester,
    ) async {
      final chrome = MediaViewerChromeVisibility()..pointerDown(1, _itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      chrome
        ..pointerReleased(1)
        ..tap()
        ..dispose();
      await tester.pump(kDoubleTapTimeout);

      expect(tester.takeException(), isNull);
    });
  });

  group('the chrome has no timer', () {
    testWidgets('stays shown with nothing touched', (tester) async {
      await open(tester);

      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(isShown(tester), isTrue);
    });

    testWidgets('a tap hides it while focus sits on a chrome button, and '
        'focus moves to the item', (tester) async {
      final viewer = await open(tester);
      await pressTab(tester);
      expect(holdsFocus(find.byType(StratumBackButton)), isTrue);

      await tapItem(tester);

      expect(isShown(tester), isFalse);
      expect(holdsFocus(find.byType(StratumBackButton)), isFalse);
      expect(FocusManager.instance.primaryFocus?.skipTraversal, isTrue);
      expect(holdsFocus(find.byType(MediaViewer)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(viewer.index, 1);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.equal);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(viewer.zoom.scale, greaterThan(1));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('fades on the theme motion', (tester) async {
      await open(tester);

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 40));

      expect(shownFraction(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
    });

    testWidgets('under reduced motion the chrome jumps at once', (
      tester,
    ) async {
      await open(tester, reduceMotion: true);

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));

      expect(shownFraction(tester), 0);

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));

      expect(shownFraction(tester), 1);
    });
  });

  group('the bands and the pill', () {
    double bandOpacity(WidgetTester tester, Finder target) => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: target, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;

    testWidgets('hide with the chrome', (tester) async {
      await open(tester);
      final pill = find.text('1 of 3');
      expect(bandOpacity(tester, find.byType(MediaViewerBand).first), 1);

      await tapItem(tester);

      expect(bandOpacity(tester, find.byType(MediaViewerBand).first), 0);
      expect(bandOpacity(tester, find.byType(MediaViewerBand).last), 0);
      expect(bandOpacity(tester, pill), 0);
    });

    testWidgets('under reduced motion the bands jump with the chrome', (
      tester,
    ) async {
      await open(tester, reduceMotion: true);

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));

      expect(bandOpacity(tester, find.byType(MediaViewerBand).first), 0);
      expect(bandOpacity(tester, find.text('1 of 3')), 0);
    });

    testWidgets('add no semantics node and take no tap', (tester) async {
      await open(tester);

      final fills = find.descendant(
        of: find.byType(MediaViewerBand),
        matching: find.byType(ColoredBox),
      );
      for (final fill in fills.evaluate()) {
        expect(
          find.ancestor(
            of: find.byWidget(fill.widget),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
        expect(
          find.ancestor(
            of: find.byWidget(fill.widget),
            matching: find.byType(IgnorePointer),
          ),
          findsWidgets,
        );
      }

      await tester.tapAt(const Offset(195, 20));
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();

      expect(isShown(tester), isFalse);
    });
  });

  group('focus stays inside the viewer', () {
    testWidgets('moves in on open and cycles back, zoom out, zoom in, the '
        'actions, previous, next, then the thumbnails', (tester) async {
      final viewer = await open(
        tester,
        initialIndex: 1,
        platform: TargetPlatform.macOS,
        actions: [
          MediaViewerAction(
            icon: PhosphorIconsRegular.shareNetwork,
            label: 'Share',
            onPressed: (_) {},
          ),
        ],
      );
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      expect(holdsFocus(find.byType(MediaViewer)), isTrue);

      final stops = <Finder>[
        find.byType(StratumBackButton),
        iconButton('Zoom out'),
        iconButton('Zoom in'),
        iconButton('Share'),
        iconButton('Previous'),
        iconButton('Next'),
        thumbnail(0),
        thumbnail(1),
        thumbnail(2),
      ];
      for (var round = 0; round < 2; round++) {
        for (final stop in stops) {
          await pressTab(tester);
          expect(holdsFocus(stop), isTrue, reason: '$stop in round $round');
          expect(holdsFocus(find.byType(MediaViewer)), isTrue);
        }
      }
    });

    testWidgets('Tab onto a hidden control shows the chrome', (tester) async {
      await open(tester);
      await tapItem(tester);
      expect(isShown(tester), isFalse);

      await pressTab(tester);
      await tester.pumpAndSettle();

      expect(holdsFocus(find.byType(StratumBackButton)), isTrue);
      expect(isShown(tester), isTrue);
    });
  });

  group('a viewer that starts with the chrome hidden', () {
    testWidgets('draws no chrome, keeps the top inset for it, and a tap brings '
        'it', (tester) async {
      await open(tester, topPadding: 44, isChromeInitiallyShown: false);
      expect(shownFraction(tester), 0);
      final hidden = tester.getSize(find.byType(MediaViewerTopBar));

      await tapItem(tester);

      expect(isShown(tester), isTrue);
      expect(tester.getSize(find.byType(MediaViewerTopBar)), hidden);
    });

    testWidgets('shows it as Tab reaches a control', (tester) async {
      await open(tester, isChromeInitiallyShown: false);

      await pressTab(tester);
      await tester.pumpAndSettle();

      expect(holdsFocus(find.byType(StratumBackButton)), isTrue);
      expect(isShown(tester), isTrue);
    });

    testWidgets('shows it while a screen reader runs', (tester) async {
      await open(tester, hasScreenReader: true, isChromeInitiallyShown: false);

      expect(isShown(tester), isTrue);
    });
  });

  group('the chrome comes and goes', () {
    Future<void> startHide(WidgetTester tester) async {
      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('the top bar slides up and the strip slides down while they '
        'fade, and both reach rest by the normal duration', (tester) async {
      await open(tester, initialIndex: 1);
      final topRest = tester.getTopLeft(find.byType(MediaViewerTopBar));
      final stripRest = tester.getTopLeft(find.byType(MediaViewerStrip));

      await startHide(tester);

      expect(shownFraction(tester), lessThan(1));
      expect(
        tester.getTopLeft(find.byType(MediaViewerTopBar)).dy,
        lessThan(topRest.dy),
      );
      expect(
        tester.getTopLeft(find.byType(MediaViewerStrip)).dy,
        greaterThan(stripRest.dy),
      );

      await tester.pumpAndSettle();

      expect(shownFraction(tester), 0);
      expect(
        tester.getTopLeft(find.byType(MediaViewerTopBar)).dy,
        topRest.dy - 24,
      );
      expect(
        tester.getTopLeft(find.byType(MediaViewerStrip)).dy,
        stripRest.dy + 24,
      );

      await tapItem(tester);

      expect(tester.getTopLeft(find.byType(MediaViewerTopBar)), topRest);
      expect(tester.getTopLeft(find.byType(MediaViewerStrip)), stripRest);
    });

    testWidgets('reduced motion: the chrome jumps to its end in one '
        'frame', (tester) async {
      await open(tester, reduceMotion: true);
      final topRest = tester.getTopLeft(find.byType(MediaViewerTopBar));

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pump();

      expect(shownFraction(tester), 0);
      expect(
        tester.getTopLeft(find.byType(MediaViewerTopBar)).dy,
        topRest.dy - 24,
      );
    });
  });

  group('the status bar', () {
    List<MethodCall> recordSystemCalls(WidgetTester tester) {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      return calls;
    }

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('hides with the chrome, shows with it, and comes back when '
          'the viewer closes on $platform', (tester) async {
        final calls = recordSystemCalls(tester);
        await open(tester, platform: platform);
        expect(lastOverlays(calls), isNull);

        await tapItem(tester);
        expect(lastOverlays(calls), ['SystemUiOverlay.bottom']);

        await tapItem(tester);
        expect(lastMode(calls), 'SystemUiMode.edgeToEdge');
        expect(lastOverlays(calls), [
          'SystemUiOverlay.top',
          'SystemUiOverlay.bottom',
        ]);

        await tapItem(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(MediaViewer), findsNothing);
        expect(lastOverlays(calls), [
          'SystemUiOverlay.top',
          'SystemUiOverlay.bottom',
        ]);
        expect(lastMode(calls), 'SystemUiMode.edgeToEdge');
      });
    }

    testWidgets('stays while a screen reader runs', (tester) async {
      final calls = recordSystemCalls(tester);
      await open(
        tester,
        platform: TargetPlatform.android,
        hasScreenReader: true,
      );
      expect(
        argumentsOf(calls, 'SystemChrome.setSystemUIOverlayStyle'),
        isNotEmpty,
      );

      await tapItem(tester);

      expect(isShown(tester), isTrue);
      expect(
        argumentsOf(calls, 'SystemChrome.setEnabledSystemUIOverlays'),
        isEmpty,
      );
      expect(
        argumentsOf(calls, 'SystemChrome.setEnabledSystemUIMode'),
        isEmpty,
      );
    });

    testWidgets('gives an outer scope its bar mode back when the chrome '
        'shows', (tester) async {
      final calls = recordSystemCalls(tester);
      await open(
        tester,
        platform: TargetPlatform.android,
        outerStyle: const SystemStyle(barMode: SystemBarMode.topOnly),
      );
      expect(lastOverlays(calls), ['SystemUiOverlay.top']);

      await tapItem(tester);
      expect(lastOverlays(calls), ['SystemUiOverlay.bottom']);

      await tapItem(tester);
      expect(lastOverlays(calls), ['SystemUiOverlay.top']);
    });

    testWidgets('sends no system call on macOS', (tester) async {
      final calls = recordSystemCalls(tester);
      await open(tester, platform: TargetPlatform.macOS);

      await tapItem(tester);

      expect(lastOverlays(calls), isNull);
      expect(lastMode(calls), isNull);
    });
  });

  group('the chrome in motion', () {
    Offset backButton(WidgetTester tester) =>
        tester.getTopLeft(find.byType(StratumBackButton));

    testWidgets('keeps the top bar in place when the status bar hides and the '
        'platform drops the top inset', (tester) async {
      await open(tester, topPadding: 80);
      final rest = backButton(tester);

      await tapItem(tester);
      tester.view.viewPadding = FakeViewPadding.zero;
      await tester.pump();

      expect(backButton(tester).dy, rest.dy - 24);

      tester.view.viewPadding = const FakeViewPadding(top: 80);
      await tapItem(tester);

      expect(backButton(tester), rest);
    });

    testWidgets('takes the live top inset once the chrome shows, with no '
        'window change after it', (tester) async {
      await open(tester, topPadding: 80);
      final rest = backButton(tester);
      await tapItem(tester);

      tester.view.viewPadding = FakeViewPadding.zero;
      tester.view.physicalSize = const Size(800, 600);
      await tester.pump();
      expect(backButton(tester).dy, rest.dy - 24);

      await tapItem(tester);
      final shown = backButton(tester);
      await tester.pumpWidget(const SizedBox());
      await open(tester);

      expect(shown, backButton(tester));
      expect(shown.dy, lessThan(rest.dy));
    });

    testWidgets('takes the smaller top inset of a new window size', (
      tester,
    ) async {
      await open(tester, topPadding: 80);
      final rest = backButton(tester);

      tester.view.viewPadding = FakeViewPadding.zero;
      tester.view.physicalSize = const Size(800, 600);
      await tester.pump();

      expect(backButton(tester).dy, lessThan(rest.dy));
    });

    testWidgets('keeps the held top inset through a new window size while '
        'the status bar hides, and takes the fresh inset once the chrome '
        'shows', (tester) async {
      await open(tester, topPadding: 80);
      final rest = backButton(tester);
      await tapItem(tester);

      tester.view.viewPadding = FakeViewPadding.zero;
      tester.view.physicalSize = const Size(800, 600);
      await tester.pump();

      expect(backButton(tester).dy, rest.dy - 24);

      await tapItem(tester);
      tester.view.viewPadding = const FakeViewPadding(top: 50);
      await tester.pump();

      expect(backButton(tester).dy, rest.dy - 30);
    });

    testWidgets('a tap that interrupts a hide reverses from where the slide '
        'is', (tester) async {
      await open(tester);
      final rest = backButton(tester);

      await tester.tapAt(const Offset(60, 300));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(const Offset(330, 600));
      await tester.pump(const Duration(milliseconds: 240));
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pump(const Duration(milliseconds: 20));
      expect(backButton(tester).dy, lessThan(rest.dy));
      expect(isShown(tester), isFalse);

      await tester.pump(const Duration(milliseconds: 11));
      await tester.pump(const Duration(milliseconds: 16));
      expect(backButton(tester).dy, lessThan(rest.dy));
      expect(backButton(tester).dy, greaterThan(rest.dy - 24));

      await tester.pumpAndSettle();
      expect(backButton(tester), rest);
      expect(isShown(tester), isTrue);
    });

    testWidgets('takes no tap on a control while it hides', (tester) async {
      await open(tester);
      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tapAt(tester.getCenter(find.byType(StratumBackButton)));
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
    });
  });
}
