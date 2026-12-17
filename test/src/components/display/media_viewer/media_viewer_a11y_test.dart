import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _phone = Size(390, 844);
const double _thumbnail = 60;
final GlobalKey _openerKey = GlobalKey();

/// A quarter of the normal motion level's 200 ms.
const Duration _quarter = Duration(milliseconds: 50);

/// Where ease-in-out sine stands a quarter of the way through.
final double _sineQuarter = Curves.easeInOutSine.transform(0.25);

void main() {
  late bool Function() isClosed;

  Future<void> open(
    WidgetTester tester, {
    int count = 3,
    int initialIndex = 0,
    List<String?>? captions,
    List<MediaViewerAction> actions = const [],
    bool disableAnimations = false,
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    StratumThemeSet? themes,
    bool settle = true,
    Object? heroTag,
    String? nextLabel,
    String? previousLabel,
    String? zoomInLabel,
    String? zoomOutLabel,
  }) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    final items = [
      for (var i = 0; i < count; i++)
        if (i == 1)
          MediaViewerItem.video(
            picture,
            caption: captions != null && i < captions.length
                ? captions[i]
                : null,
          )
        else
          MediaViewerItem.image(
            picture,
            heroTag: i == 0 ? heroTag : null,
            caption: captions != null && i < captions.length
                ? captions[i]
                : null,
          ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: disableAnimations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: StratumThemeApplication(
            themes: themes ?? defaultThemeSet,
            themeMode: mode,
            highContrast: highContrast,
            child: child!,
          ),
        ),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.square(
            key: _openerKey,
            dimension: _thumbnail,
            child: heroTag == null
                ? null
                : Hero(tag: heroTag, child: const SizedBox.expand()),
          ),
        ),
      ),
    );
    var closed = false;
    isClosed = () => closed;
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: items,
        initialIndex: initialIndex,
        actions: actions,
        nextLabel: nextLabel,
        previousLabel: previousLabel,
        zoomInLabel: zoomInLabel,
        zoomOutLabel: zoomOutLabel,
      ).whenComplete(() => closed = true),
    );
    if (settle) await tester.pumpAndSettle();
  }

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  Finder pageAt(int position) => find.byWidgetPredicate(
    (widget) => widget is MediaViewerPage && widget.position == position,
  );

  MediaViewerState viewerOf(WidgetTester tester) =>
      tester.state<MediaViewerState>(find.byType(MediaViewer));

  List<String> actionLabels(WidgetTester tester, Finder item) {
    final ids =
        tester.getSemantics(item).getSemanticsData().customSemanticsActionIds ??
        const <int>[];
    return [for (final id in ids) CustomSemanticsAction.getAction(id)!.label!];
  }

  void perform(WidgetTester tester, Finder item, String label) {
    final node = tester.getSemantics(item);
    final id = node.getSemanticsData().customSemanticsActionIds!.firstWhere(
      (id) => CustomSemanticsAction.getAction(id)!.label == label,
    );
    node.owner!.performAction(node.id, SemanticsAction.customAction, id);
  }

  double chromeOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(MediaViewerChromeFade),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  double routeOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(MediaViewer),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  double pagerOffset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(MediaViewerPager),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;

  Future<void> tapItem(WidgetTester tester) async {
    await tester.tapAt(tester.getCenter(pageAt(1)));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
  }

  double stripOffset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(Scrollable),
        ),
      )
      .position
      .pixels;

  /// How far [now] has moved from [start] toward [end], from 0 to 1.
  double progress(double start, double now, double end) =>
      (now - start) / (end - start);

  Future<void> doubleTap(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
  }

  group('actions on the item', () {
    testWidgets('the item offers next, previous, zoom in, and close at 1x', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, initialIndex: 1);

      expect(
        actionLabels(tester, pageAt(2)),
        unorderedEquals(['Next', 'Previous', 'Zoom in', 'Close']),
      );
      handle.dispose();
    });

    testWidgets('each action does what its button does', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, initialIndex: 1);
      final item = pageAt(2);

      perform(tester, item, 'Zoom in');
      await tester.pumpAndSettle();
      expect(viewerOf(tester).zoom.scale, greaterThan(1));
      expect(actionLabels(tester, item), containsAll(['Zoom out', 'Zoom in']));

      perform(tester, item, 'Zoom out');
      await tester.pumpAndSettle();
      expect(viewerOf(tester).zoom.scale, closeTo(1, 1e-6));

      perform(tester, item, 'Next');
      await tester.pumpAndSettle();
      expect(viewerOf(tester).index, 2);

      perform(tester, pageAt(3), 'Previous');
      await tester.pumpAndSettle();
      expect(viewerOf(tester).index, 1);

      perform(tester, pageAt(2), 'Close');
      await tester.pumpAndSettle();
      expect(isClosed(), isTrue);
      handle.dispose();
    });

    testWidgets('the names the Developer passes replace the built-in action '
        'names', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        initialIndex: 1,
        nextLabel: 'Onward',
        previousLabel: 'Back',
        zoomInLabel: 'Bigger',
        zoomOutLabel: 'Smaller',
      );
      expect(
        actionLabels(tester, pageAt(2)),
        containsAll(['Onward', 'Back', 'Bigger']),
      );

      perform(tester, pageAt(2), 'Bigger');
      await tester.pumpAndSettle();

      final labels = actionLabels(tester, pageAt(2));
      expect(labels, contains('Smaller'));
      for (final builtIn in ['Next', 'Previous', 'Zoom in', 'Zoom out']) {
        expect(labels, isNot(contains(builtIn)));
      }
      handle.dispose();
    });

    testWidgets('only the item in view offers actions, not a neighbor exposed '
        'mid-swipe', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, initialIndex: 1);

      final gesture = await tester.startGesture(tester.getCenter(pageAt(2)));
      for (var i = 0; i < 5; i++) {
        await gesture.moveBy(const Offset(-20, 0));
        await tester.pump(_quarter);
      }

      expect(actionLabels(tester, pageAt(2)), isNotEmpty);
      expect(actionLabels(tester, pageAt(3)), isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('the first item has no previous action, the last no next, and '
        'a lone item neither', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      final first = actionLabels(tester, pageAt(1));
      expect(first, contains('Next'));
      expect(first, isNot(contains('Previous')));

      await tester.pumpWidget(const SizedBox());
      await open(tester, initialIndex: 2);
      final last = actionLabels(tester, pageAt(3));
      expect(last, contains('Previous'));
      expect(last, isNot(contains('Next')));

      await tester.pumpWidget(const SizedBox());
      await open(tester, count: 1);
      final lone = actionLabels(tester, pageAt(1));
      expect(lone, isNot(contains('Next')));
      expect(lone, isNot(contains('Previous')));
      expect(lone, containsAll(['Zoom in', 'Close']));
      handle.dispose();
    });

    testWidgets('the item has no zoom in action at 4x and no zoom out action '
        'at 1x', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      final item = pageAt(1);
      expect(actionLabels(tester, item), isNot(contains('Zoom out')));

      while (viewerOf(tester).zoom.canZoomIn) {
        viewerOf(tester).zoom.zoomIn();
        await tester.pumpAndSettle();
      }

      final labels = actionLabels(tester, item);
      expect(labels, contains('Zoom out'));
      expect(labels, isNot(contains('Zoom in')));
      handle.dispose();
    });
  });

  group('reduced motion', () {
    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      final verb = reduced ? 'shows' : 'still moves to';

      Future<void> start(WidgetTester tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await open(tester, disableAnimations: app);
      }

      Future<void> restart(WidgetTester tester) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await open(tester, disableAnimations: app);
      }

      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a next press $verb the next item at rest', (tester) async {
        await start(tester);
        await tester.tap(iconButton('Next'));
        await tester.pumpAndSettle();
        final target = pagerOffset(tester);

        await restart(tester);
        await tester.tap(iconButton('Next'));
        await tester.pump();
        final settled = closeTo(target, 0.5);
        expect(pagerOffset(tester), reduced ? settled : isNot(settled));
      });

      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a zoom in press $verb the settled scale', (tester) async {
        await start(tester);
        await tester.tap(iconButton('Zoom in'));
        await tester.pumpAndSettle();
        final target = viewerOf(tester).zoom.scale;

        await restart(tester);
        await tester.tap(iconButton('Zoom in'));
        await tester.pump();
        final scale = viewerOf(tester).zoom.scale;
        expect(
          scale,
          reduced ? closeTo(target, 1e-6) : isNot(closeTo(target, 1e-6)),
        );
      });

      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a double tap $verb the settled scale', (tester) async {
        await start(tester);
        final at = tester.getCenter(pageAt(1));
        await doubleTap(tester, at);
        final target = viewerOf(tester).zoom.scale;

        await restart(tester);
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(at);
        await tester.pump();
        final scale = viewerOf(tester).zoom.scale;
        expect(
          scale,
          reduced ? closeTo(target, 1e-6) : isNot(closeTo(target, 1e-6)),
        );
      });

      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a tap on the item the chrome '
          '${reduced ? 'has hidden' : 'is still hiding'}', (tester) async {
        await start(tester);
        await tapItem(tester);
        await tester.pumpAndSettle();
        final target = chromeOpacity(tester);
        expect(target, 0);

        await restart(tester);
        await tapItem(tester);
        await tester.pump();
        expect(chromeOpacity(tester), reduced ? target : isNot(target));
      });
    }

    testWidgets('reduced motion: a drag on the item still follows the finger', (
      tester,
    ) async {
      await open(tester, disableAnimations: true);
      final start = tester.getRect(pageAt(1)).left;

      final gesture = await tester.startGesture(tester.getCenter(pageAt(1)));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(-10, 0));
        await tester.pump(_quarter);
      }

      expect(tester.getRect(pageAt(1)).left, lessThan(start - 40));
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('every other motion eases on one curve', () {
    testWidgets('paging eases in and out on a sine', (tester) async {
      await open(tester);
      final start = pagerOffset(tester);
      await tester.tap(iconButton('Next'));
      await tester.pump();
      await tester.pump(_quarter);
      final mid = pagerOffset(tester);
      await tester.pumpAndSettle();
      final end = pagerOffset(tester);

      expect(progress(start, mid, end), closeTo(_sineQuarter, 0.02));
    });

    testWidgets('a zoom button eases the scale on a sine', (tester) async {
      await open(tester);
      await tester.tap(iconButton('Zoom in'));
      await tester.pump();
      await tester.pump(_quarter);
      final mid = viewerOf(tester).zoom.scale;
      await tester.pumpAndSettle();
      final end = viewerOf(tester).zoom.scale;

      expect(progress(1, mid, end), closeTo(_sineQuarter, 0.02));
    });

    testWidgets('the chrome fades on a sine', (tester) async {
      await open(tester);
      await tapItem(tester);
      await tester.pump(_quarter);

      expect(
        progress(1, chromeOpacity(tester), 0),
        closeTo(_sineQuarter, 0.02),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('the viewer fades in on a sine', (tester) async {
      await open(tester, settle: false);
      await tester.pump();
      await tester.pump(_quarter);

      expect(routeOpacity(tester), closeTo(_sineQuarter, 0.02));
      await tester.pumpAndSettle();
    });

    testWidgets('the enlarge from and shrink to a thumbnail run on a sine', (
      tester,
    ) async {
      await open(tester, heroTag: 'thumbnail');
      final hero = tester.widget<Hero>(
        find.descendant(of: pageAt(1), matching: find.byType(Hero)),
      );

      expect(hero.curve, Curves.easeInOutSine);
      expect(hero.reverseCurve, Curves.easeInOutSine);
    });

    testWidgets('the thumbnail strip follows the item on a sine', (
      tester,
    ) async {
      await open(tester, count: 10);
      final start = stripOffset(tester);
      viewerOf(tester).showItem(7);
      await tester.pump();
      await tester.pump();
      await tester.pump(_quarter);
      final mid = stripOffset(tester);
      await tester.pumpAndSettle();
      final end = stripOffset(tester);

      expect(progress(start, mid, end), closeTo(_sineQuarter, 0.02));
    });

    testWidgets('a short release settles the item back on a sine', (
      tester,
    ) async {
      await open(tester);
      final dismiss = tester.state<MediaViewerDismissState>(
        find.byType(MediaViewerDismiss),
      );
      final gesture = await tester.startGesture(tester.getCenter(pageAt(1)));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -10));
        await tester.pump(_quarter);
      }
      await tester.pump(const Duration(milliseconds: 400));
      final released = dismiss.offset.value;
      await gesture.up();
      await tester.pump();
      await tester.pump(_quarter);

      expect(
        progress(released, dismiss.offset.value, 0),
        closeTo(_sineQuarter, 0.02),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('the picture crossfades on a sine', (tester) async {
      await open(tester);

      expect(
        tester.widget<CoverPicture>(find.byType(CoverPicture).first).fadeCurve,
        Curves.easeInOutSine,
      );
    });
  });

  group('mouse cursors', () {
    testWidgets(
      'mouse cursor: each button and the item show the cursor of a tap '
      'surface',
      (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        await open(
          tester,
          actions: [
            MediaViewerAction(
              icon: PhosphorIconsRegular.shareNetwork,
              label: 'Save',
              onPressed: (_) {},
            ),
          ],
        );

        for (final label in ['Zoom in', 'Next', 'Save']) {
          expect(
            await cursorAt(tester, tester.getCenter(iconButton(label))),
            plain,
            reason: label,
          );
        }
        expect(
          await cursorAt(
            tester,
            tester.getCenter(find.byType(StratumCloseButton)),
          ),
          plain,
        );
        expect(await cursorAt(tester, tester.getCenter(pageAt(1))), plain);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'mouse cursor: a zoom button disabled at its limit shows the forbidden '
      'cursor',
      (tester) async {
        await open(tester);
        expect(
          await cursorAt(tester, tester.getCenter(iconButton('Zoom out'))),
          SystemMouseCursors.forbidden,
        );

        while (viewerOf(tester).zoom.canZoomIn) {
          viewerOf(tester).zoom.zoomIn();
          await tester.pumpAndSettle();
        }
        expect(
          await cursorAt(tester, tester.getCenter(iconButton('Zoom in'))),
          SystemMouseCursors.forbidden,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, captions: ['First', 'Second', 'Third']);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the close button and its '
        'focused look differs from idle', (tester) async {
      await open(tester);
      Color look() {
        late Color color;
        expect(
          tester.renderObject(
            find.descendant(
              of: find.byType(StratumCloseButton),
              matching: find.byType(StratumFocusBorder),
            ),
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

      final idle = look();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(look(), isNot(isSameColorAs(idle)));
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await open(
        tester,
        textScale: 2,
        captions: ['A caption that wraps at twice the size', null, null],
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('screen reader: the viewer reads as a named route and each '
        'item as one image node', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Media viewer')),
        isSemantics(label: 'Media viewer', scopesRoute: true, namesRoute: true),
      );
      expect(
        tester.getSemantics(pageAt(1)),
        isSemantics(label: 'Image 1 of 3', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final contrast in [
          StratumHighContrastMode.off,
          StratumHighContrastMode.on,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await open(
            tester,
            mode: mode,
            highContrast: contrast,
            captions: ['First', 'Second', 'Third'],
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the current thumbnail also shows a '
        'border and a larger size under high contrast', (tester) async {
      await open(
        tester,
        mode: ThemeMode.dark,
        highContrast: StratumHighContrastMode.on,
      );
      final thumbs = find.descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).image != null,
        ),
      );
      BoxDecoration decorationOf(int i) =>
          tester.widget<DecoratedBox>(thumbs.at(i)).decoration as BoxDecoration;

      expect(decorationOf(0).border, isNotNull);
      expect(decorationOf(1).border, isNull);
      expect(
        tester.getSize(thumbs.at(0)).width,
        greaterThan(tester.getSize(thumbs.at(1)).width),
      );
    });

    testWidgets('pointer and drag: each gesture has a tap or double tap that '
        'does the same', (tester) async {
      await open(tester, count: 5);
      final zoom = viewerOf(tester).zoom;

      await tester.tap(iconButton('Zoom in'));
      await tester.pumpAndSettle();
      expect(zoom.scale, greaterThan(1));
      await tester.tap(iconButton('Zoom out'));
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1, 1e-6));

      await tester.tap(iconButton('Next'));
      await tester.pumpAndSettle();
      expect(viewerOf(tester).index, 1);
      await tester.tap(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.bySemanticsLabel('Image 5 of 5'),
        ),
      );
      await tester.pumpAndSettle();
      expect(viewerOf(tester).index, 4);

      await tester.pumpWidget(const SizedBox());
      await open(tester, count: 5);
      await doubleTap(tester, tester.getCenter(pageAt(1)));
      expect(viewerOf(tester).zoom.scale, greaterThan(1));
      await doubleTap(tester, tester.getCenter(pageAt(1)));
      expect(viewerOf(tester).zoom.scale, closeTo(1, 1e-6));

      await tester.pumpWidget(const SizedBox());
      await open(tester, count: 5);
      await tester.tap(find.byType(StratumCloseButton));
      await tester.pumpAndSettle();
      expect(isClosed(), isTrue);
    });

    testWidgets('theme look: the counter color follows the theme with no '
        'custom style', (tester) async {
      Color counter() => tester.widget<Text>(find.text('1 of 3')).style!.color!;
      await open(tester, mode: ThemeMode.dark);
      final normal = counter();

      await tester.pumpWidget(const SizedBox());
      await open(
        tester,
        mode: ThemeMode.dark,
        themes: StratumThemeSet(light: fakeTheme, dark: fakeTheme),
      );

      expect(counter(), isNot(isSameColorAs(normal)));
    });
  });
}
