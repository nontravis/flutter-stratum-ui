import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../media/fake_picture.dart';
import 'fake_open_with_action.dart';
import 'load_reports.dart';
import 'media_viewer_clip_host.dart' show tapSide;

const Size _phone = Size(390, 844);
const Size _tablet = Size(800, 844);
const double _thumbnail = 60;
final GlobalKey _openerKey = GlobalKey();

/// A quarter of the normal motion level's 200 ms.
const Duration _quarter = Duration(milliseconds: 50);

/// Where ease-in-out sine stands a quarter of the way through.
final double _sineQuarter = Curves.easeInOutSine.transform(0.25);

final GlobalKey _screenKey = GlobalKey();

void main() {
  late bool Function() isClosed;

  Future<void> open(
    WidgetTester tester, {
    int count = 3,
    int initialIndex = 0,
    List<String?>? captions,
    String? title,
    String? subtitle,
    List<MediaViewerAction> actions = const [],
    bool disableAnimations = false,
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    StratumThemeSet? themes,
    bool settle = true,
    Object? tag,
    String? nextLabel,
    String? previousLabel,
    String? zoomInLabel,
    String? zoomOutLabel,
    TargetPlatform? platform,
    Size window = _tablet,
    Color? pictureColor,
  }) async {
    if (platform != null) {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
    }
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      final image = await createTestImage(width: 64, height: 48, cache: false);
      picture = ReadyPicture(
        pictureColor == null ? image : await _filled(image, pictureColor),
      );
    });
    final items = [
      for (var i = 0; i < count; i++)
        if (i == 1)
          MediaViewerItem.video(
            picture,
            title: title,
            subtitle: subtitle,
            caption: captions != null && i < captions.length
                ? captions[i]
                : null,
          )
        else
          MediaViewerItem.image(
            picture,
            title: title,
            subtitle: subtitle,
            tag: i == 0 ? tag : null,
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
            child: RepaintBoundary(key: _screenKey, child: child),
          ),
        ),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.square(
            key: _openerKey,
            dimension: _thumbnail,
            child: tag == null
                ? null
                : SharedElement(
                    tag: tag,
                    borderRadius: BorderRadius.zero,
                    fit: BoxFit.cover,
                    child: const SizedBox.expand(),
                  ),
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

  Future<void> openWithFullChrome(
    WidgetTester tester, {
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  }) => open(
    tester,
    mode: mode,
    highContrast: highContrast,
    captions: ['A caption', 'Second', 'Third'],
    title: 'A title',
    subtitle: 'A subtitle',
    platform: TargetPlatform.macOS,
    actions: [
      for (final label in ['Share', 'Save', 'Print'])
        MediaViewerAction(
          icon: PhosphorIconsRegular.shareNetwork,
          label: label,
          onPressed: (_) {},
        ),
    ],
  );

  void expectChromeContrast(
    WidgetTester tester, {
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    String reason = '',
  }) {
    Color textColor(String text) =>
        tester.widget<Text>(find.text(text)).style!.color!;
    Color iconColor(Finder button) {
      final icon = find.descendant(of: button, matching: find.byType(Icon));
      return tester.widget<Icon>(icon.first).color ??
          IconTheme.of(tester.element(icon.first)).color!;
    }

    final colors = {
      'title': textColor('A title'),
      'subtitle': textColor('A subtitle'),
      'counter': textColor('1 of 3'),
      'caption': textColor('A caption'),
      'back icon': iconColor(find.byType(StratumBackButton)),
      'zoom in icon': iconColor(iconButton('Zoom in')),
      'action icon': iconColor(iconButton('Share')),
      'more icon': iconColor(iconButton('More')),
    };

    final context = tester.element(find.byType(MediaViewer));
    final band = mediaViewerBandColor(context);
    final pill = mediaViewerPillColor(StratumTheme.of(context));
    for (final MapEntry(:key, :value) in colors.entries) {
      // Figma draws the subtitle below 4.5:1 on the default band.
      if (key == 'subtitle' && highContrast == StratumHighContrastMode.off) {
        continue;
      }
      final backdrop = Color.alphaBlend(
        key == 'counter' ? pill : band,
        Colors.white,
      );
      final ratio = _contrast(Color.alphaBlend(value, backdrop), backdrop);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: '$reason$key');
    }
  }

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

  double groundOpacity(WidgetTester tester) => tester
      .widget<ContainerLayout>(
        find
            .descendant(
              of: find.byType(MediaViewerDismiss),
              matching: find.byType(ContainerLayout),
            )
            .first,
      )
      .style!
      .backgroundColor!
      .a;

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

  testWidgets('a zoom that reaches a limit changes the actions of the item and '
      'rebuilds no page', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    final zoom = viewerOf(tester).zoom;
    final center = tester.getCenter(find.byType(MediaViewer));
    zoom.zoomBy(2, center);
    await tester.pumpAndSettle();
    expect(actionLabels(tester, pageAt(1)), contains('Zoom in'));
    final page = tester.widget(pageAt(1));

    zoom.zoomBy(2, center);
    await tester.pumpAndSettle();

    expect(actionLabels(tester, pageAt(1)), isNot(contains('Zoom in')));
    expect(tester.widget(pageAt(1)), same(page));
    handle.dispose();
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
        await open(
          tester,
          disableAnimations: app,
          platform: TargetPlatform.macOS,
        );
      }

      Future<void> restart(WidgetTester tester) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await open(
          tester,
          disableAnimations: app,
          platform: TargetPlatform.macOS,
        );
      }

      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a next press $verb the next item at rest', (tester) async {
        await start(tester);
        await tapSide(tester, iconButton('Next'));
        await tester.pumpAndSettle();
        final target = pagerOffset(tester);

        await restart(tester);
        await tapSide(tester, iconButton('Next'));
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
          '${reduced ? 'has hidden and slid' : 'is still hiding'}', (
        tester,
      ) async {
        double topBarTop() =>
            tester.getTopLeft(find.byType(MediaViewerTopBar)).dy;
        await start(tester);
        await tapItem(tester);
        await tester.pumpAndSettle();
        final target = chromeOpacity(tester);
        final slid = topBarTop();
        expect(target, 0);

        await restart(tester);
        await tapItem(tester);
        await tester.pump();
        expect(chromeOpacity(tester), reduced ? target : isNot(target));
        expect(topBarTop(), reduced ? slid : isNot(slid));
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
      await tapSide(tester, iconButton('Next'));
      await tester.pump();
      await tester.pump(_quarter);
      final mid = pagerOffset(tester);
      await tester.pumpAndSettle();
      final end = pagerOffset(tester);

      expect(progress(start, mid, end), closeTo(_sineQuarter, 0.02));
    });

    testWidgets('a zoom button eases the scale on a sine', (tester) async {
      await open(tester, platform: TargetPlatform.macOS);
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

    testWidgets('the ground under the item fades in on a sine', (tester) async {
      await open(tester, settle: false);
      await tester.pump();
      await tester.pump(_quarter);

      expect(groundOpacity(tester), closeTo(_sineQuarter, 0.02));
      await tester.pumpAndSettle();
    });

    testWidgets('the enlarge from and shrink to a thumbnail run on a sine', (
      tester,
    ) async {
      await open(tester, tag: 'thumbnail', settle: false);
      // The route's first frame, then the one that draws the flight.
      await tester.pump();
      await tester.pump();
      await tester.pump(_quarter);
      final opening = tester.widget<SharedElementFlightView>(
        find.byType(SharedElementFlightView),
      );

      // Material's easeInOut stands 0.017 off the sine here.
      expect(opening.progress.value, closeTo(_sineQuarter, 0.005));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      await tester.pump(_quarter * 3);
      final closing = tester.widget<SharedElementFlightView>(
        find.byType(SharedElementFlightView),
      );

      expect(closing.progress.value, closeTo(_sineQuarter, 0.005));
      await tester.pumpAndSettle();
    });

    testWidgets('the thumbnail strip follows the item on a sine', (
      tester,
    ) async {
      await open(tester, count: 40, initialIndex: 12);
      final start = stripOffset(tester);
      viewerOf(tester).showItem(16);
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
      'mouse cursor: each button and each thumbnail show the cursor of a tap '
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
            tester.getCenter(find.byType(StratumBackButton)),
          ),
          plain,
        );
        final thumbnails = find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(StratumInkWell),
        );
        expect(
          await cursorAt(tester, tester.getCenter(thumbnails.at(1))),
          plain,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'mouse cursor: a picture, a video poster, and the black around them '
      'keep the arrow',
      (tester) async {
        // Wider than the picture, so black shows at its sides.
        await open(tester, window: const Size(1200, 600));

        for (final position in [1, 2]) {
          viewerOf(tester).showItem(position - 1);
          await tester.pumpAndSettle();
          final item = tester.getRect(pageAt(position));
          for (final at in [
            item.centerLeft + const Offset(150, 0),
            item.center,
          ]) {
            expect(
              await cursorAt(tester, at),
              SystemMouseCursors.basic,
              reason: 'item $position at $at',
            );
          }
        }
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

    testWidgets('contrast: every chrome text and icon color over the band on '
        'a white picture keeps 4.5:1', (tester) async {
      await openWithFullChrome(tester);

      expectChromeContrast(tester);
    });

    testWidgets('contrast: under high contrast the bands keep 80% black and '
        'every chrome text and icon color keeps 4.5:1', (tester) async {
      await openWithFullChrome(
        tester,
        highContrast: StratumHighContrastMode.on,
      );

      final context = tester.element(find.byType(MediaViewer));
      expect(
        mediaViewerBandColor(context),
        StratumTheme.of(context).transparent.black.p80,
      );
      expectChromeContrast(tester, highContrast: StratumHighContrastMode.on);
    });

    testWidgets('contrast: the previous and next carets keep 3:1 over a '
        'white full-width picture and video, at rest, hovered, and pressed', (
      tester,
    ) async {
      await open(tester, pictureColor: Colors.white);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      Future<void> expectCaret(String label, String state) async {
        final box = tester.getRect(iconButton(label));
        final pixels = await pixelsOf(tester, find.byKey(_screenKey));
        // Inside the round ground and clear of the glyph.
        final under = pixels.at(box.center - const Offset(0, 17));
        final icon = find.descendant(
          of: iconButton(label),
          matching: find.byType(Icon),
        );
        final caret = Color.alphaBlend(tester.widget<Icon>(icon).color!, under);
        expect(
          _contrast(caret, under),
          greaterThanOrEqualTo(3),
          reason: '$label $state',
        );
      }

      Future<void> expectEveryState(String label, String item) async {
        await mouse.moveTo(_tablet.center(Offset.zero));
        await tester.pumpAndSettle();
        await mouse.moveTo(_tablet.center(Offset.zero));
        await tester.pumpAndSettle();
        final center = tester.getCenter(iconButton(label));
        // The picture reaches the window's side the button lies on.
        final side = await pixelsOf(tester, find.byKey(_screenKey));
        final edge = label == 'Next' ? _tablet.width - 1 : 0.0;
        expect(side.at(Offset(edge, center.dy)), const Color(0xFFFFFFFF));

        await expectCaret(label, 'at rest on a $item');
        await mouse.moveTo(center);
        await tester.pumpAndSettle();
        await expectCaret(label, 'hovered on a $item');
        await mouse.down(center);
        await tester.pump(const Duration(milliseconds: 300));
        await expectCaret(label, 'pressed on a $item');
        await mouse.cancel();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
      }

      await expectEveryState('Next', 'picture');
      viewerOf(tester).showItem(1);
      await tester.pumpAndSettle();
      await expectEveryState('Previous', 'video');
      await expectEveryState('Next', 'video');
    });

    testWidgets('keyboard and focus: Tab reaches the back arrow and its '
        'focused look differs from idle', (tester) async {
      await open(tester);
      Color look() {
        late Color color;
        expect(
          tester.renderObject(
            find.descendant(
              of: find.byType(StratumBackButton),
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

    testWidgets('screen reader and keyboard: More reads its name, opens on '
        'Enter, and Esc closes it with focus back on More', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, platform: TargetPlatform.android, window: _phone);
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      bool moreHasFocus() {
        final focused = FocusManager.instance.primaryFocus?.context;
        return focused != null &&
            find
                .descendant(
                  of: find.byType(StratumPopupMenu),
                  matching: find.byElementPredicate(
                    (element) => identical(element, focused),
                  ),
                )
                .evaluate()
                .isNotEmpty;
      }

      for (var i = 0; i < 10 && !moreHasFocus(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(moreHasFocus(), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Zoom in'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Zoom in'), findsNothing);
      expect(moreHasFocus(), isTrue);
      handle.dispose();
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

    testWidgets(
      'screen reader: a title that scrolls in the top bar reads whole '
      'as one node',
      (tester) async {
        final handle = tester.ensureSemantics();
        final title = List.filled(40, 'word').join(' ');
        await open(
          tester,
          window: const Size(360, 640),
          textScale: 2,
          title: title,
        );

        final scrollable = find.descendant(
          of: find.byType(MediaViewerTopBar),
          matching: find.byType(Scrollable),
        );
        expect(
          tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
          greaterThan(0),
        );
        final node = tester.getSemantics(find.text(title));
        expect(node.label, title);
        expect(tester.takeException(), isNull);
        handle.dispose();
      },
    );

    testWidgets('screen reader: the strip reports how many items it holds', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, count: 12);
      int? childCountBelow(SemanticsNode node) {
        final own = node.getSemanticsData().scrollChildCount;
        if (own != null) return own;
        int? found;
        node.visitChildren((child) {
          found ??= childCountBelow(child);
          return found == null;
        });
        return found;
      }

      expect(
        childCountBelow(tester.getSemantics(find.byType(MediaViewerStrip))),
        12,
      );
      handle.dispose();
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

    testWidgets('contrast in every theme: text contrast and the painted chrome '
        'colors pass in every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final contrast in [
          StratumHighContrastMode.off,
          StratumHighContrastMode.on,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await openWithFullChrome(tester, mode: mode, highContrast: contrast);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          expectChromeContrast(
            tester,
            highContrast: contrast,
            reason: '$mode $contrast ',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the current thumbnail is also wider than '
        'the others and reads as selected under high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        mode: ThemeMode.dark,
        highContrast: StratumHighContrastMode.on,
      );
      final thumbs = find.descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumInkWell),
      );

      Size cropOf(int index) => tester.getSize(
        find
            .descendant(of: thumbs.at(index), matching: find.byType(ClipRRect))
            .first,
      );

      expect(cropOf(0).width, greaterThan(cropOf(1).width));
      expect(cropOf(0).height, cropOf(1).height);
      expect(
        tester.getSemantics(thumbs.at(0)),
        isSemantics(label: 'Image 1 of 3', isSelected: true),
      );
      expect(
        tester.getSemantics(thumbs.at(2)),
        isSemantics(label: 'Image 3 of 3', isSelected: false),
      );
      handle.dispose();
    });

    testWidgets('pointer and drag: each gesture has a tap or double tap that '
        'does the same', (tester) async {
      await open(tester, count: 5, platform: TargetPlatform.macOS);
      final zoom = viewerOf(tester).zoom;

      await tester.tap(iconButton('Zoom in'));
      await tester.pumpAndSettle();
      expect(zoom.scale, greaterThan(1));
      await tester.tap(iconButton('Zoom out'));
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1, 1e-6));

      await tapSide(tester, iconButton('Next'));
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
      await tester.tap(find.byType(StratumBackButton));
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

  group('file pages', () {
    /// A text file whose load fails, so its page shows the card with Retry.
    MediaViewerFile failing(String name) => MediaViewerFile.load(
      (_) async => throw StateError('no network'),
      name: name,
    );

    Future<void> openFiles(
      WidgetTester tester,
      List<MediaViewerItem> items, {
      int initialIndex = 0,
      Size window = _phone,
      List<String> actions = const [],
      MediaViewerReadyAction? openWith,
    }) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
          home: SizedBox(key: _openerKey),
        ),
      );
      unawaited(
        showMediaViewer(
          tester.element(find.byKey(_openerKey)),
          items: items,
          initialIndex: initialIndex,
          actions: [
            for (final label in actions)
              MediaViewerAction(
                icon: PhosphorIconsRegular.shareNetwork,
                label: label,
                onPressed: (_) {},
              ),
            if (openWith != null) MediaViewerAction.ready(openWith),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder openWithOn(int position) => find.descendant(
      of: pageAt(position),
      matching: find.byType(MediaViewerOpenWithButton),
    );

    Finder retryOn(int position) => find.descendant(
      of: pageAt(position),
      matching: find.byWidgetPredicate(
        (widget) => widget is StratumButton && widget.label == 'Retry',
      ),
    );

    Finder thumbnail(int index) => find
        .descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(StratumInkWell),
        )
        .at(index);

    bool holdsFocus(Finder finder) {
      final focused = FocusManager.instance.primaryFocus?.context;
      return focused != null &&
          find
              .descendant(
                of: finder,
                matching: find.byElementPredicate(
                  (element) => identical(element, focused),
                ),
              )
              .evaluate()
              .isNotEmpty;
    }

    Future<void> pressTab(WidgetTester tester, {bool isBack = false}) async {
      if (isBack) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (isBack) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
    }

    /// Tabs until [stop] holds focus.
    Future<void> tabTo(WidgetTester tester, Finder stop) async {
      for (var i = 0; i < 12 && !holdsFocus(stop); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(holdsFocus(stop), isTrue);
    }

    List<MediaViewerItem> failingItems() => [
      for (final name in ['one.txt', 'two.txt', 'three.txt'])
        MediaViewerItem.file(failing(name)),
    ];

    testFailedLoads("keyboard and focus: Tab reaches the card's buttons after "
        'More and before previous', (tester) async {
      await openFiles(
        tester,
        failingItems(),
        initialIndex: 1,
        actions: ['Share', 'Save', 'Print'],
      );
      final stops = <Finder>[
        find.byType(StratumBackButton),
        iconButton('Share'),
        iconButton('Save'),
        find.byType(StratumPopupMenu),
        retryOn(2),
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
        }
      }
      // The last stop holds focus, so Shift+Tab walks the rest backwards.
      for (final stop in stops.reversed.skip(1)) {
        await pressTab(tester, isBack: true);
        expect(holdsFocus(stop), isTrue, reason: '$stop going back');
      }
    });

    testFailedLoads('keyboard and focus: paging away from a card whose button '
        'holds focus keeps focus on the new page', (tester) async {
      await openFiles(tester, failingItems());
      for (var i = 0; i < 6 && !holdsFocus(retryOn(1)); i++) {
        await pressTab(tester);
      }
      expect(holdsFocus(retryOn(1)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
      expect(holdsFocus(find.byType(MediaViewer)), isTrue);
      await pressTab(tester);
      expect(holdsFocus(retryOn(2)), isTrue);
    });

    testFailedLoads(
      'keyboard and focus: Retry leaves focus on the item, and Tab '
      'reaches Retry again when the load fails again',
      (tester) async {
        final again = Completer<Uint8List>();
        var calls = 0;
        final file = MediaViewerFile.load((_) {
          calls++;
          return calls == 1
              ? Future.error(StateError('offline'))
              : again.future;
        }, name: 'one.txt');
        await openFiles(
          tester,
          [
            MediaViewerItem.file(failing('zero.txt')),
            MediaViewerItem.file(file),
            MediaViewerItem.file(failing('two.txt')),
          ],
          initialIndex: 1,
          actions: ['Share', 'Save', 'Print'],
        );
        await tabTo(tester, retryOn(2));

        // The spinner never settles, so the frames are counted.
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(holdsFocus(find.byType(StratumPopupMenu)), isFalse);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Print'), findsNothing);

        again.completeError(StateError('offline'));
        await tester.pumpAndSettle();
        await pressTab(tester);
        expect(holdsFocus(retryOn(2)), isTrue);
      },
    );

    testFailedLoads('keyboard and focus: a reload run by Open with on a failed '
        "card keeps focus on the item's page", (tester) async {
      final again = Completer<Uint8List>();
      var calls = 0;
      final file = MediaViewerFile.load((_) {
        calls++;
        return calls == 1 ? Future.error(StateError('offline')) : again.future;
      }, name: 'one.txt');
      await openFiles(
        tester,
        [
          MediaViewerItem.file(failing('zero.txt')),
          MediaViewerItem.file(file),
          MediaViewerItem.file(failing('two.txt')),
        ],
        initialIndex: 1,
        actions: ['Share', 'Save', 'Print'],
        openWith: _ReadingOpenWith(),
      );
      await tabTo(tester, openWithOn(2));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(holdsFocus(find.byType(StratumPopupMenu)), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(holdsFocus(iconButton('Previous')), isTrue);

      again.complete(utf8.encode('hello'));
      await tester.pumpAndSettle();
    });

    testWidgets('keyboard and focus: Open with keeps focus while it runs on a '
        'card that stays up', (tester) async {
      final gate = Completer<void>();
      await openFiles(tester, [
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(8), name: 'one.pdf'),
        ),
      ], openWith: FakeOpenWithAction(gate: gate));
      await tabTo(tester, openWithOn(1));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(holdsFocus(openWithOn(1)), isTrue);

      gate.complete();
      await tester.pumpAndSettle();
      expect(holdsFocus(openWithOn(1)), isTrue);
    });

    testWidgets('keyboard and focus: Tab from a selection on a text page '
        'goes on to previous', (tester) async {
      await openFiles(
        tester,
        [
          for (final name in ['one.txt', 'two.txt', 'three.txt'])
            MediaViewerItem.file(
              MediaViewerFile.bytes(utf8.encode('hello there'), name: name),
            ),
        ],
        initialIndex: 1,
        window: _tablet,
      );
      await tester.tap(find.text('hello there'), kind: PointerDeviceKind.mouse);
      // The click's own toggle of the chrome runs before Tab does.
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();

      await pressTab(tester);

      expect(holdsFocus(iconButton('Previous')), isTrue);
    });
  });
}

/// An Open with action that reads the file before it ends, as a real one does.
class _ReadingOpenWith extends FakeOpenWithAction {
  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    await run.file();
    return super.run(run);
  }
}

/// [image]'s size filled with [color].
Future<ui.Image> _filled(ui.Image image, Color color) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(color, BlendMode.src);
  final picture = recorder.endRecording();
  final filled = await picture.toImage(image.width, image.height);
  picture.dispose();
  image.dispose();
  return filled;
}

extension on RenderedPixels {
  Color at(Offset point) {
    final start = (point.dy.floor() * width + point.dx.floor()) * 4;
    return Color.fromARGB(
      rgba[start + 3],
      rgba[start],
      rgba[start + 1],
      rgba[start + 2],
    );
  }
}

double _luminance(Color color) => color.computeLuminance();

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}
