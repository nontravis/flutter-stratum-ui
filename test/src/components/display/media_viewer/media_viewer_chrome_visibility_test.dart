import 'dart:async';

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _phone = Size(390, 844);
const Offset _itemSpot = Offset(195, 422);
const Duration _hideDelay = Duration(seconds: 3);
final GlobalKey _openerKey = GlobalKey();
final ValueNotifier<bool> _screenReader = ValueNotifier(false);

void main() {
  Future<MediaViewerState> open(
    WidgetTester tester, {
    bool hasScreenReader = false,
    bool reduceMotion = false,
    List<MediaViewerAction> actions = const [],
    int initialIndex = 0,
  }) async {
    _screenReader.value = hasScreenReader;
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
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
              child: child!,
            ),
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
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
        tester.getSemantics(find.bySemanticsLabel('Close')).label,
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
      final viewer = await open(tester);
      await tapItem(tester);
      final zoomIn = tester.getCenter(iconButton('Zoom in'));

      await tester.tapAt(zoomIn);
      await tester.pump(kDoubleTapTimeout * 2);

      expect(viewer.zoom.scale, 1);
    });
  });

  group('the chrome hides itself', () {
    testWidgets('after 3 seconds', (tester) async {
      await open(tester);

      await tester.pump(const Duration(seconds: 1));
      expect(isShown(tester), isTrue);

      await tester.pump(_hideDelay);
      await tester.pumpAndSettle();
      expect(isShown(tester), isFalse);
    });

    testWidgets('counts its 3 seconds from start, not from creation', (
      tester,
    ) async {
      final visibility = MediaViewerChromeVisibility();
      addTearDown(visibility.dispose);

      await tester.pump(_hideDelay * 2);
      expect(visibility.isShown, isTrue);

      visibility.start();
      await tester.pump(const Duration(seconds: 2));
      expect(visibility.isShown, isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(visibility.isShown, isFalse);
    });

    testWidgets('never while a screen reader runs', (tester) async {
      await open(tester, hasScreenReader: true);

      await tester.pump(_hideDelay * 4);
      await tester.pumpAndSettle();

      expect(isShown(tester), isTrue);
    });

    testWidgets('not while focus sits on a chrome control, and 3 seconds '
        'after it leaves', (tester) async {
      await open(tester);

      await pressTab(tester);
      expect(holdsFocus(find.byType(StratumCloseButton)), isTrue);
      await tester.pump(_hideDelay * 4);
      await tester.pumpAndSettle();
      expect(isShown(tester), isTrue);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(_hideDelay + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(isShown(tester), isFalse);
    });

    testWidgets('not while the pointer hovers a control, and 3 seconds after '
        'it leaves', (tester) async {
      await open(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: _itemSpot);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(iconButton('Zoom in')));
      await tester.pump(_hideDelay * 4);
      await tester.pumpAndSettle();
      expect(isShown(tester), isTrue);

      await mouse.moveTo(_itemSpot);
      await tester.pump(_hideDelay + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(isShown(tester), isFalse);
    });

    testWidgets('fades on the theme motion', (tester) async {
      await open(tester);

      await tester.pump(_hideDelay);
      await tester.pump(const Duration(milliseconds: 40));

      expect(shownFraction(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
    });

    testWidgets('under reduced motion the chrome jumps at once', (
      tester,
    ) async {
      await open(tester, reduceMotion: true);

      await tester.pump(_hideDelay + const Duration(milliseconds: 1));

      expect(shownFraction(tester), 0);

      await tester.tapAt(_itemSpot);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));

      expect(shownFraction(tester), 1);
    });
  });

  group('focus stays inside the viewer', () {
    testWidgets('moves in on open and cycles close, zoom out, zoom in, the '
        'actions, previous, next, then the thumbnails', (tester) async {
      final viewer = await open(
        tester,
        initialIndex: 1,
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
        find.byType(StratumCloseButton),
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

    testWidgets('Tab between two controls of one group shows a chrome hidden '
        'by a tap', (tester) async {
      await open(tester);
      await pressTab(tester);
      expect(holdsFocus(find.byType(StratumCloseButton)), isTrue);
      await tapItem(tester);
      expect(isShown(tester), isFalse);

      await pressTab(tester);
      await tester.pumpAndSettle();

      expect(holdsFocus(find.byType(StratumCloseButton)), isFalse);
      expect(isShown(tester), isTrue);
    });

    testWidgets('Tab onto a hidden control shows the chrome, and it stays '
        'while focus sits there', (tester) async {
      await open(tester);
      await tapItem(tester);
      expect(isShown(tester), isFalse);

      await pressTab(tester);
      await tester.pumpAndSettle();

      expect(holdsFocus(find.byType(StratumCloseButton)), isTrue);
      expect(isShown(tester), isTrue);
      await tester.pump(_hideDelay * 4);
      expect(isShown(tester), isTrue);
    });
  });
}
