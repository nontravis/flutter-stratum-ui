import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/rendering.dart'
    show OffsetLayer, RenderBox, RenderParagraph, ShaderMaskLayer;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart'
    show TapTargetPadding, drawnRectOf;
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_action_runner.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_box.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart' show showSides;

const Size _phone = Size(390, 844);
const Size _smallPhone = Size(360, 640);
const Size _tablet = Size(800, 1000);
final GlobalKey _openerKey = GlobalKey();

final Finder _titleScrollable = find.descendant(
  of: find.byType(MediaViewerTopBar),
  matching: find.byType(Scrollable),
);

/// The scroll position of the top bar's title block.
ScrollPosition _titleScroll(WidgetTester tester) =>
    tester.state<ScrollableState>(_titleScrollable).position;

void main() {
  late List<ReadyPicture> pictures;
  late bool Function() isClosed;

  Future<void> open(
    WidgetTester tester, {
    int count = 10,
    int initialIndex = 0,
    List<String?>? captions,
    List<String?>? titles,
    List<String?>? subtitles,
    List<MediaViewerAction> actions = const [],
    Locale locale = const Locale('en'),
    Size window = _phone,
    double textScale = 1,
    EdgeInsets viewPadding = EdgeInsets.zero,
    String? semanticLabel,
    String? zoomInLabel,
    String? zoomOutLabel,
    String? nextLabel,
    String? previousLabel,
    String? moreLabel,
    String? videoBadgeLabel,
    String Function(int position, int count, MediaViewerItem item)?
    positionLabelBuilder,
    String? savedLabel,
    String? copiedLabel,
    String? noAppLabel,
    String Function(String action)? actionFailedLabelBuilder,
    String? emptyFileLabel,
    String? tooLongLabel,
    String? cannotPreviewLabel,
    String? openWithLabel,
    String? retryLabel,
    String Function(int page, int count)? pdfPageLabelBuilder,
    List<MediaViewerItem> Function(ReadyPicture picture)? itemsOf,
    TargetPlatform platform = TargetPlatform.macOS,
    StratumThemeData? theme,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      pictures = [ReadyPicture(await createTestImage(width: 64, height: 48))];
    });
    String? captionOf(int i) =>
        captions != null && i < captions.length ? captions[i] : null;
    String? at(List<String?>? list, int i) =>
        list != null && i < list.length ? list[i] : null;
    final list =
        itemsOf?.call(pictures[0]) ??
        [
          for (var i = 0; i < (captions?.length ?? count); i++)
            if (i == 1)
              MediaViewerItem.video(
                pictures[0],
                caption: captionOf(i),
                title: at(titles, i),
                subtitle: at(subtitles, i),
              )
            else
              MediaViewerItem.image(
                pictures[0],
                caption: captionOf(i),
                title: at(titles, i),
                subtitle: at(subtitles, i),
              ),
        ];
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('th'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: viewPadding,
            viewPadding: viewPadding,
          ),
          child: StratumThemeApplication(
            themes: theme == null
                ? defaultThemeSet
                : StratumThemeSet(light: theme),
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    var closed = false;
    isClosed = () => closed;
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: list,
        initialIndex: initialIndex,
        actions: actions,
        semanticLabel: semanticLabel,
        zoomInLabel: zoomInLabel,
        zoomOutLabel: zoomOutLabel,
        nextLabel: nextLabel,
        previousLabel: previousLabel,
        moreLabel: moreLabel,
        videoBadgeLabel: videoBadgeLabel,
        positionLabelBuilder: positionLabelBuilder,
        savedLabel: savedLabel,
        copiedLabel: copiedLabel,
        noAppLabel: noAppLabel,
        actionFailedLabelBuilder: actionFailedLabelBuilder,
        emptyFileLabel: emptyFileLabel,
        tooLongLabel: tooLongLabel,
        cannotPreviewLabel: cannotPreviewLabel,
        openWithLabel: openWithLabel,
        retryLabel: retryLabel,
        pdfPageLabelBuilder: pdfPageLabelBuilder,
      ).whenComplete(() => closed = true),
    );
    await tester.pumpAndSettle();
  }

  MediaViewerState viewerOf(WidgetTester tester) =>
      tester.state<MediaViewerState>(find.byType(MediaViewer));

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  bool isDisabled(WidgetTester tester, String label) =>
      tester.widget<StratumIconButton>(iconButton(label)).disabled;

  double startOf(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dx;

  /// The default light theme with its `space` tokens in [space] set to the
  /// same pixels on every window size.
  StratumThemeData spaceTheme(Map<String, double> space) =>
      defaultThemeSet.light.copyWith(
        space: {
          ...defaultThemeSet.light.space,
          for (final MapEntry(:key, :value) in space.entries)
            key: StratumByWindowSize.all(StratumDimension.fixed(value)),
        },
      );

  Rect drawnOf(WidgetTester tester, Finder finder) {
    final box = tester.renderObject<RenderBox>(finder);
    return drawnRectOf(box).shift(box.localToGlobal(Offset.zero));
  }

  MediaViewerAction action(
    String label, [
    void Function(MediaViewerItem)? run,
    IconData icon = PhosphorIconsRegular.shareNetwork,
  ]) => MediaViewerAction(icon: icon, label: label, onPressed: run ?? (_) {});

  Finder menuRow(String label) =>
      find.descendant(of: find.byType(MenuList), matching: find.text(label));

  Future<void> openMore(WidgetTester tester, [String label = 'More']) async {
    await tester.tap(iconButton(label));
    await tester.pumpAndSettle();
  }

  double rowTop(WidgetTester tester, String label) =>
      tester.getTopLeft(menuRow(label)).dy;

  group('the top bar', () {
    testWidgets("with no inset the row's center sits 40 px from the top, the "
        'bar is 72 px tall, and the side padding is 10 px', (tester) async {
      await open(
        tester,
        window: _tablet,
        actions: [action('Save'), action('Share')],
      );

      final back = tester.getRect(find.byType(StratumBackButton));
      expect(back.center.dy, closeTo(40, 0.01));
      expect(back.left, closeTo(10, 0.01));
      expect(tester.getSize(find.byType(MediaViewerTopBar)).height, 72);
      expect(
        tester.getRect(iconButton('Share')).right,
        closeTo(_tablet.width - 10, 0.01),
      );
    });

    testWidgets('at desktop width the side padding is the page-space-half '
        'token of that window size', (tester) async {
      await open(tester, window: const Size(1280, 800));

      final token = StratumTheme.of(
        tester.element(find.byType(MediaViewerTopBar)),
      ).space.pageSpaceHalf;
      expect(
        tester.getRect(find.byType(StratumBackButton)).left,
        closeTo(token, 0.01),
      );
    });

    for (final window in [_phone, const Size(1280, 800)]) {
      for (final platform in [
        TargetPlatform.macOS,
        TargetPlatform.iOS,
        TargetPlatform.android,
      ]) {
        testWidgets(
          'on $platform at ${window.width.toInt()} px the previous and next '
          'buttons draw their box the page-space-half token from the window '
          'edges',
          (tester) async {
            await open(
              tester,
              window: window,
              platform: platform,
              initialIndex: 1,
            );

            final token = StratumTheme.of(
              tester.element(find.byType(MediaViewerTopBar)),
            ).space.pageSpaceHalf;
            Rect drawn(String label) {
              final box = tester.renderObject<RenderBox>(iconButton(label));
              return drawnRectOf(box).shift(box.localToGlobal(Offset.zero));
            }

            expect(drawn('Previous').left, closeTo(token, 0.01));
            expect(drawn('Next').right, closeTo(window.width - token, 0.01));
          },
        );
      }
    }

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    ]) {
      testWidgets('on $platform every top bar button draws a 40 px box and a '
          'tap 2 px outside it still presses', (tester) async {
        await open(
          tester,
          window: _tablet,
          platform: platform,
          actions: [action('Save'), action('Share'), action('Mark')],
        );

        final buttons = [
          find.byType(StratumBackButton),
          iconButton('Zoom out'),
          iconButton('Zoom in'),
          iconButton('Save'),
          iconButton('Share'),
          iconButton('More'),
        ];
        for (final button in buttons) {
          final box = tester.renderObject<RenderBox>(button);
          expect(drawnRectOf(box).size, const Size(40, 40), reason: '$button');
        }
        final back = tester.getRect(find.byType(StratumBackButton));
        final drawnLeft = back.center.dx - 20;
        await tester.tapAt(Offset(drawnLeft - 2, back.center.dy));
        await tester.pumpAndSettle();
        expect(isClosed(), isTrue);
      });
    }

    for (final size in [WidgetSize.small, WidgetSize.large]) {
      testWidgets('under a theme whose default button size is $size every top '
          'bar button still draws 40 x 40 and the bar keeps its height', (
        tester,
      ) async {
        await open(
          tester,
          window: _tablet,
          actions: [action('Save'), action('Share'), action('Mark')],
          theme: defaultThemeSet.light.copyWith(
            defaultWidgetSize: StratumByWindowSize.all(size),
          ),
        );

        for (final button in [
          find.byType(StratumBackButton),
          iconButton('Zoom out'),
          iconButton('Zoom in'),
          iconButton('Save'),
          iconButton('Share'),
          iconButton('More'),
        ]) {
          expect(drawnOf(tester, button).size, const Size(40, 40));
        }
        expect(tester.getSize(find.byType(MediaViewerTopBar)).height, 72);
      });
    }

    testWidgets('a theme whose top and bottom spacing is below the Android '
        'tap padding asserts nothing and pads the bar by no less than 0', (
      tester,
    ) async {
      await open(
        tester,
        platform: TargetPlatform.android,
        theme: spaceTheme({'lg': 2, 'sm': 2}),
      );

      expect(tester.takeException(), isNull);
      final padding = tester
          .widget<Padding>(
            find
                .descendant(
                  of: find.byType(MediaViewerTopBar),
                  matching: find.byType(Padding),
                )
                .first,
          )
          .padding;
      expect(padding.isNonNegative, isTrue);
    });

    for (final (platform, barPad) in [
      (TargetPlatform.macOS, 2.0),
      (TargetPlatform.android, 4.0),
    ]) {
      testWidgets('on $platform a page-space-half below the tap padding puts '
          'the drawn box on the padding in the bar, and the side buttons the '
          'width of a scrollbar in', (tester) async {
        final sidePad = StratumScrollbarMetrics.of(StratumScrollbarLook.custom)
            .barThickness;
        await open(
          tester,
          platform: platform,
          initialIndex: 1,
          theme: spaceTheme({'page-space-half': 0}),
        );

        expect(tester.takeException(), isNull);
        expect(
          drawnOf(tester, find.byType(StratumBackButton)).left,
          closeTo(barPad, 0.01),
        );
        expect(
          drawnOf(tester, iconButton('Previous')).left,
          closeTo(sidePad, 0.01),
        );
        expect(
          drawnOf(tester, iconButton('Next')).right,
          closeTo(_phone.width - sidePad, 0.01),
        );
      });
    }

    testWidgets("with a 47 px top inset the row's center sits 67 px from the "
        'top', (tester) async {
      await open(tester, viewPadding: const EdgeInsets.only(top: 47));

      expect(
        tester.getRect(find.byType(StratumBackButton)).center.dy,
        closeTo(67, 0.01),
      );
      expect(tester.getSize(find.byType(MediaViewerTopBar)).height, 99);
    });

    testWidgets('with a 30 px left inset the back arrow starts 38 px from the '
        'left edge', (tester) async {
      await open(tester, viewPadding: const EdgeInsets.only(left: 30));

      expect(
        tester.getRect(find.byType(StratumBackButton)).left,
        closeTo(38, 0.01),
      );
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('on $platform a tap 2 px above the 40 px row still presses '
          'the back arrow', (tester) async {
        await open(tester, platform: platform);

        final back = tester.getRect(find.byType(StratumBackButton));
        await tester.tapAt(Offset(back.center.dx, 20 - 2));
        await tester.pumpAndSettle();

        expect(isClosed(), isTrue);
      });
    }

    testWidgets('the top bar reads, in order, back, then the trailing buttons, '
        'and the back arrow reads Close and closes the viewer', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        window: _tablet,
        initialIndex: 2,
        actions: [action('Save'), action('Share')],
      );

      final order = [
        startOf(tester, find.byType(StratumBackButton)),
        startOf(tester, iconButton('Zoom out')),
        startOf(tester, iconButton('Zoom in')),
        startOf(tester, iconButton('Save')),
        startOf(tester, iconButton('Share')),
      ];
      expect(order, [...order]..sort());
      expect(order.toSet(), hasLength(order.length));
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      handle.dispose();

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();
      expect(isClosed(), isTrue);
    });

    testWidgets('the title and subtitle of the item in view show '
        'start-aligned and change once the page settles', (tester) async {
      await open(
        tester,
        count: 3,
        titles: ['First', 'Second', 'Third'],
        subtitles: ['one', 'two', 'three'],
      );
      final back = tester.getRect(find.byType(StratumBackButton));
      final title = tester.getRect(find.text('First'));
      final subtitle = tester.getRect(find.text('one'));

      expect(title.left, greaterThanOrEqualTo(back.right));
      expect(subtitle.left, closeTo(title.left, 0.5));
      expect(subtitle.top, greaterThanOrEqualTo(title.bottom));
      expect(find.text('Second'), findsNothing);

      final drag = await tester.startGesture(const Offset(195, 422));
      for (var i = 0; i < 6; i++) {
        await drag.moveBy(const Offset(-20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsNothing);
      for (var i = 0; i < 10; i++) {
        await drag.moveBy(const Offset(-20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await drag.up();
      await tester.pumpAndSettle();

      expect(find.text('Second'), findsOneWidget);
      expect(find.text('two'), findsOneWidget);
      expect(find.text('First'), findsNothing);
    });

    testWidgets('with no title and no subtitle the middle stays empty', (
      tester,
    ) async {
      await open(tester, window: _tablet, count: 3, actions: [action('Save')]);

      final back = tester.getRect(find.byType(StratumBackButton));
      final firstButton = tester.getRect(iconButton('Zoom out'));
      expect(
        find.descendant(
          of: find.byType(MediaViewerTopBar),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
      expect(firstButton.left, greaterThan(back.right));
    });

    testWidgets('an empty title and subtitle draw no text in the middle', (
      tester,
    ) async {
      await open(tester, count: 3, titles: [''], subtitles: ['']);

      expect(
        find.descendant(
          of: find.byType(MediaViewerTopBar),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
    });

    testWidgets('at 200% text scale a long title and subtitle wrap whole and '
        'overlap no button', (tester) async {
      await open(
        tester,
        window: _smallPhone,
        textScale: 2,
        titles: ['A long title wraps'],
        subtitles: ['A long subtitle wraps'],
        actions: [action('Save')],
      );

      for (final needle in ['long title', 'long subtitle']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.textContaining(needle),
        );
        expect(
          paragraph.size.height,
          greaterThan(paragraph.getMaxIntrinsicHeight(double.infinity) * 1.5),
          reason: needle,
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: needle);
      }
      final text = tester
          .getRect(find.textContaining('long title'))
          .expandToInclude(
            tester.getRect(find.textContaining('long subtitle')),
          );
      for (final button in [
        find.byType(StratumBackButton),
        iconButton('Save'),
        iconButton('More'),
      ]) {
        expect(text.overlaps(tester.getRect(button)), isFalse);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('under right-to-left text the back arrow sits at the right '
        'and points right', (tester) async {
      await open(tester, locale: const Locale('ar'), titles: ['Title']);

      expect(
        tester.getCenter(find.byType(StratumBackButton)).dx,
        greaterThan(195),
      );
      expect(
        tester.getRect(find.text('Title')).right,
        lessThanOrEqualTo(tester.getRect(find.byType(StratumBackButton)).left),
      );
      expect(
        find.descendant(
          of: find.byType(StratumBackButton),
          matching: find.byWidgetPredicate(
            (w) => w is Transform && w.transform.storage[0] == -1,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('draws no counter for a single item', (tester) async {
      await open(tester, count: 1);

      expect(find.textContaining(' of '), findsNothing);
      expect(find.byType(StratumBackButton), findsOneWidget);
    });

    testWidgets('with a single item, zoom in, zoom out, and close still work', (
      tester,
    ) async {
      await open(tester, window: _tablet, count: 1);
      final zoom = tester
          .state<MediaViewerState>(find.byType(MediaViewer))
          .zoom;

      await tester.tap(iconButton('Zoom in'));
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1.5, 1e-6));

      await tester.tap(iconButton('Zoom out'));
      await tester.pumpAndSettle();
      expect(zoom.scale, 1);

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();
      expect(isClosed(), isTrue);
      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('disables zoom out at 1x and zoom in at 4x', (tester) async {
      await open(tester, window: _tablet);
      expect(isDisabled(tester, 'Zoom out'), isTrue);
      expect(isDisabled(tester, 'Zoom in'), isFalse);

      for (var i = 0; i < 6; i++) {
        await tester.tap(iconButton('Zoom in'));
        await tester.pumpAndSettle();
      }

      expect(isDisabled(tester, 'Zoom in'), isTrue);
      expect(isDisabled(tester, 'Zoom out'), isFalse);
    });

    testWidgets('a zoom button steps the item and the item stays in the '
        'viewer', (tester) async {
      await open(tester, window: _tablet);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));

      await tester.tap(iconButton('Zoom in'));
      await tester.pumpAndSettle();
      expect(state.zoom.scale, closeTo(1.5, 1e-6));

      await tester.tap(iconButton('Zoom out'));
      await tester.pumpAndSettle();
      expect(state.zoom.scale, closeTo(1, 1e-6));
    });

    testWidgets('a zoom frame rebuilds the zoom buttons only when a limit is '
        'reached or left', (tester) async {
      await open(tester);
      final zoom = tester
          .state<MediaViewerState>(find.byType(MediaViewer))
          .zoom;
      final center = tester.getCenter(find.byType(MediaViewer));
      final rebuilt = <Type>[];
      debugOnRebuildDirtyWidget = (element, _) =>
          rebuilt.add(element.widget.runtimeType);
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      zoom.zoomBy(1.2, center);
      await tester.pump();
      rebuilt.clear();
      for (var i = 0; i < 5; i++) {
        zoom.zoomBy(1.1, center);
        await tester.pump();
      }
      debugOnRebuildDirtyWidget = null;

      expect(zoom.scale, greaterThan(1.5));
      expect(rebuilt, isNot(contains(StratumIconButton)));
      expect(rebuilt, isNot(contains(StratumBackButton)));
    });

    testWidgets('the back arrow closes the viewer', (tester) async {
      await open(tester);

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
      expect(isClosed(), isTrue);
    });

    testWidgets('an action runs with the item in view and closes nothing', (
      tester,
    ) async {
      final received = <MediaViewerItem>[];
      await open(tester, actions: [action('Save', received.add)]);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      state.showItem(1);
      await tester.pumpAndSettle();
      await tester.tap(iconButton('Save'));
      await tester.pumpAndSettle();

      expect(received, [widget.items[1]]);
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(isClosed(), isFalse);
    });

    testWidgets('leaves the middle of the item free for its own touches', (
      tester,
    ) async {
      await open(tester, captions: [null, null]);

      final hit = tester.hitTestOnBinding(_phone.center(Offset.zero));

      expect(
        hit.path.map((entry) => entry.target.runtimeType.toString()),
        isNot(contains('RenderParagraph')),
      );
    });

    testWidgets(
      'target size: every chrome button holds 44 px on a desktop platform',
      (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, actions: [action('Save')]);

        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(44, 44), link: ''),
          ),
        );
        handle.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('five actions on a 360 px phone overflow nothing and the last '
        'one stays reachable in More', (tester) async {
      final pressed = <String>[];
      await open(
        tester,
        window: _smallPhone,
        platform: TargetPlatform.android,
        actions: [
          for (var i = 1; i <= 5; i++)
            action('Act $i', (_) => pressed.add('Act $i')),
        ],
      );
      expect(tester.takeException(), isNull);

      await openMore(tester);
      await tester.tap(menuRow('Act 5'));
      await tester.pumpAndSettle();

      expect(pressed, ['Act 5']);
      expect(tester.takeException(), isNull);
      expect(find.byType(StratumBackButton).hitTestable(), findsOneWidget);
    });

    testWidgets('at 200% text scale on a 360 px phone with five actions a long '
        'title and subtitle wrap and overlap no button', (tester) async {
      await open(
        tester,
        window: _smallPhone,
        textScale: 2,
        platform: TargetPlatform.android,
        titles: ['A long title wraps'],
        subtitles: ['A long subtitle wraps'],
        actions: [for (var i = 1; i <= 5; i++) action('Act $i')],
      );

      expect(tester.takeException(), isNull);
      final title = tester.renderObject<RenderParagraph>(
        find.textContaining('long title'),
      );
      expect(
        title.size.height,
        greaterThan(title.getMaxIntrinsicHeight(double.infinity) * 1.5),
      );
      final text = tester
          .getRect(find.textContaining('long title'))
          .expandToInclude(
            tester.getRect(find.textContaining('long subtitle')),
          );
      for (final button in [
        find.byType(StratumBackButton),
        iconButton('Act 1'),
        iconButton('Act 2'),
        iconButton('More'),
      ]) {
        expect(text.overlaps(tester.getRect(button)), isFalse);
      }
    });

    testWidgets('at 200% text scale on a 360 px phone a three-line title and '
        'a subtitle wrap whole and overflow nothing', (tester) async {
      await open(
        tester,
        window: _smallPhone,
        textScale: 2,
        platform: TargetPlatform.android,
        titles: ['Lake holiday'],
        subtitles: ['A long subtitle wraps'],
        actions: [for (var i = 1; i <= 5; i++) action('Act $i')],
      );

      expect(tester.takeException(), isNull);
      final title = tester.renderObject<RenderParagraph>(
        find.textContaining('Lake holiday'),
      );
      final oneLine = title.getMaxIntrinsicHeight(double.infinity);
      expect(title.size.height / oneLine, closeTo(3, 0.01));
    });

    testWidgets('a one-line title at normal text size needs no scrolling', (
      tester,
    ) async {
      await open(tester, titles: ['Lake holiday'], subtitles: ['May']);

      expect(_titleScroll(tester).maxScrollExtent, 0);
    });

    group('a title taller than the top bar allows', () {
      final longTitle = List.filled(40, 'word').join(' ');

      Future<void> openLong(
        WidgetTester tester, {
        EdgeInsets viewPadding = EdgeInsets.zero,
      }) => open(
        tester,
        window: _smallPhone,
        viewPadding: viewPadding,
        textScale: 2,
        platform: TargetPlatform.android,
        titles: [longTitle, longTitle],
        subtitles: ['A long subtitle wraps', 'A long subtitle wraps'],
        actions: [for (var i = 1; i <= 5; i++) action('Act $i')],
      );

      testWidgets('overflows nothing and keeps the top bar within a quarter '
          'of the window', (tester) async {
        await openLong(tester);

        expect(tester.takeException(), isNull);
        final band = tester.getRect(find.byType(MediaViewerBand).first);
        final pill = tester.getRect(
          find
              .descendant(
                of: find.byType(MediaViewerCounter),
                matching: find.byType(ContainerLayout),
              )
              .first,
        );
        final gap = StratumTheme.of(
          tester.element(find.byType(MediaViewerTopBar)),
        ).space.sm;
        expect(
          band.height,
          lessThanOrEqualTo(_smallPhone.height * 0.25 + 0.01),
        );
        expect(pill.top - band.bottom, closeTo(gap, 0.01));
        expect(_titleScroll(tester).maxScrollExtent, greaterThan(0));
      });

      testWidgets('scrolls to its last line on a drag while every button '
          'stays in the bar', (tester) async {
        await openLong(tester);
        final bar = tester.getRect(find.byType(MediaViewerTopBar));
        final buttons = [
          find.byType(StratumBackButton),
          iconButton('Act 1'),
          iconButton('Act 2'),
          iconButton('More'),
        ];
        final before = [for (final b in buttons) tester.getRect(b)];

        await tester.drag(_titleScrollable, const Offset(0, -2000));
        await tester.pumpAndSettle();

        final scroll = _titleScroll(tester);
        expect(scroll.pixels, scroll.maxScrollExtent);
        for (var i = 0; i < buttons.length; i++) {
          final rect = tester.getRect(buttons[i]);
          expect(rect, before[i]);
          expect(bar.contains(rect.center), isTrue);
          expect(buttons[i].hitTestable(), findsOneWidget);
        }
        final band = tester.getRect(find.byType(MediaViewerBand).first);
        expect(band.bottom, closeTo(bar.bottom, 0.01));
        expect(tester.takeException(), isNull);
      });

      testWidgets('scrolls through its padding to both edges of the bar', (
        tester,
      ) async {
        await openLong(tester, viewPadding: const EdgeInsets.only(top: 40));
        final bar = tester.getRect(find.byType(MediaViewerBand).first);
        final title = find.text(longTitle);
        // At rest it starts where the buttons do, whose 48 px tap targets reach
        // 4 px over their drawn 40.
        expect(tester.getTopLeft(title).dy, closeTo(40 - 4, 0.01));

        final scroll = _titleScroll(tester);
        scroll.jumpTo(scroll.maxScrollExtent / 2);
        await tester.pump();

        final view = tester.getRect(_titleScrollable);
        final shown = tester.getRect(title).intersect(view);
        expect(shown.top, closeTo(bar.top, 0.01));
        expect(shown.bottom, closeTo(bar.bottom, 0.01));
      });

      testWidgets('starts at its top again on the next item', (tester) async {
        await openLong(tester);
        await tester.drag(_titleScrollable, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(_titleScroll(tester).pixels, greaterThan(0));

        tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
        await tester.pumpAndSettle();

        expect(_titleScroll(tester).pixels, 0);
      });

      testWidgets('scrolls on a mouse wheel and the page stays', (
        tester,
      ) async {
        await openLong(tester);
        final pointer = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(
          pointer.hover(tester.getCenter(_titleScrollable)),
        );

        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
        await tester.pump();

        expect(_titleScroll(tester).pixels, greaterThan(0));
        final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
        expect(state.index, 0);
      });
    });

    testWidgets(
      "the counter sits on its own row below the bar, centered on the viewer's "
      'axis',
      (tester) async {
        await open(tester, initialIndex: 2, actions: [action('Save')]);

        final counter = tester.getRect(find.text('3 of 10'));
        expect(counter.center.dx, closeTo(195, 0.5));
        expect(
          counter.top,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.byType(StratumBackButton)).dy,
          ),
        );
      },
    );

    testWidgets('the counter uses tabular figures', (tester) async {
      await open(tester);

      final style = tester.widget<Text>(find.text('1 of 10')).style!;
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    testWidgets(
      'at 200% text scale with a narrow window the counter wraps whole and '
      'never clips',
      (tester) async {
        await open(
          tester,
          window: const Size(200, 640),
          textScale: 2,
          positionLabelBuilder: (position, count, _) =>
              'Picture number $position out of the $count in this set',
        );

        final counter = tester.renderObject<RenderParagraph>(
          find.textContaining('Picture number 1'),
        );
        expect(counter.didExceedMaxLines, isFalse);
        expect(
          counter.size.height,
          greaterThan(counter.getMinIntrinsicHeight(double.infinity)),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('the counter hides and shows with the chrome', (tester) async {
      await open(tester);
      double opacity() => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text('1 of 10'),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      expect(opacity(), 1);

      await tester.tapAt(const Offset(195, 422));
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(opacity(), 0);

      await tester.tapAt(const Offset(195, 422));
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(opacity(), 1);
    });

    testWidgets('target size: every chrome button meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        platform: TargetPlatform.android,
        actions: [action('Save')],
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(44, 44), link: ''),
        ),
      );
      handle.dispose();
    });
  });

  group('the More menu', () {
    testWidgets('with four actions on a phone, the bar shows the first two '
        'then More, and More lists zoom out, zoom in, and the other two '
        'actions by icon and label', (tester) async {
      await open(
        tester,
        platform: TargetPlatform.android,
        actions: [
          action('Act 1'),
          action('Act 2'),
          action('Act 3', null, PhosphorIconsRegular.trash),
          action('Act 4', null, PhosphorIconsRegular.heart),
        ],
      );

      final order = [
        startOf(tester, iconButton('Act 1')),
        startOf(tester, iconButton('Act 2')),
        startOf(tester, iconButton('More')),
      ];
      expect(order, [...order]..sort());
      expect(iconButton('Zoom in'), findsNothing);
      expect(iconButton('Zoom out'), findsNothing);
      expect(iconButton('Act 3'), findsNothing);

      await openMore(tester);

      final rows = ['Zoom out', 'Zoom in', 'Act 3', 'Act 4'];
      final tops = [for (final row in rows) rowTop(tester, row)];
      expect(tops, [...tops]..sort());
      expect(tops.toSet(), hasLength(rows.length));
      expect(
        find.descendant(
          of: find.byType(MenuList),
          matching: find.byIcon(PhosphorIconsRegular.trash),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MenuList),
          matching: find.byIcon(PhosphorIconsRegular.heart),
        ),
        findsOneWidget,
      );
    });

    testWidgets('with four actions on macOS, the bar shows zoom out, zoom in, '
        'the first two, then More with the other two', (tester) async {
      await open(
        tester,
        window: _tablet,
        actions: [for (var i = 1; i <= 4; i++) action('Act $i')],
      );

      final order = [
        startOf(tester, iconButton('Zoom out')),
        startOf(tester, iconButton('Zoom in')),
        startOf(tester, iconButton('Act 1')),
        startOf(tester, iconButton('Act 2')),
        startOf(tester, iconButton('More')),
      ];
      expect(order, [...order]..sort());
      expect(order.toSet(), hasLength(order.length));

      await openMore(tester);

      expect(menuRow('Act 3'), findsOneWidget);
      expect(menuRow('Act 4'), findsOneWidget);
      expect(menuRow('Zoom in'), findsNothing);
      expect(menuRow('Act 1'), findsNothing);
    });

    Future<void> pumpBar(
      WidgetTester tester, {
      required Size window,
      required List<MediaViewerAction> actions,
      TargetPlatform platform = TargetPlatform.macOS,
    }) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final zoom = MediaViewerZoomController(vsync: tester);
      addTearDown(zoom.dispose);
      final index = ValueNotifier<int>(0);
      final canZoom = ValueNotifier<bool>(true);
      late ReadyPicture picture;
      await tester.runAsync(() async {
        picture = ReadyPicture(await createTestImage(width: 64, height: 48));
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Align(
            alignment: Alignment.topCenter,
            child: MediaViewerTopBar(
              items: [MediaViewerItem.image(picture, title: 'Lake holiday')],
              index: index,
              actions: actions,
              zoom: zoom,
              canZoomIn: canZoom,
              canZoomOut: canZoom,
              onClose: () {},
              runner: MediaViewerActionRunner(),
              onReadyPressed: (_, _, _) {},
              onFocusLeaving: () {},
            ),
          ),
        ),
      );
    }

    testWidgets('in a 320 px wide window the zoom commands sit in More and '
        'the title keeps a positive width with four actions', (tester) async {
      await pumpBar(
        tester,
        window: const Size(320, 640),
        actions: [for (var i = 1; i <= 4; i++) action('Act $i')],
      );

      expect(tester.takeException(), isNull);
      expect(iconButton('Zoom in'), findsNothing);
      expect(tester.getSize(find.text('Lake holiday')).width, greaterThan(0));
    });

    for (final platform in TargetPlatform.values) {
      testWidgets('in a compact window on $platform the zoom commands sit in '
          'More and not on the bar', (tester) async {
        await pumpBar(
          tester,
          window: _phone,
          platform: platform,
          actions: [action('Act 1')],
        );

        expect(iconButton('Zoom in'), findsNothing);
        expect(iconButton('Zoom out'), findsNothing);
        await openMore(tester);
        expect(menuRow('Zoom in'), findsOneWidget);
        expect(menuRow('Zoom out'), findsOneWidget);
      });
    }

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('in a tablet window on $platform the zoom buttons stay on '
          'the bar', (tester) async {
        await pumpBar(
          tester,
          window: _tablet,
          platform: platform,
          actions: [action('Act 1')],
        );

        expect(iconButton('Zoom in'), findsOneWidget);
        expect(iconButton('Zoom out'), findsOneWidget);
        expect(iconButton('More'), findsNothing);
      });
    }

    testWidgets('the bar switches to More below 600 px and keeps the zoom '
        'buttons from 600 px', (tester) async {
      await pumpBar(
        tester,
        window: const Size(599, 900),
        actions: [action('Act 1')],
      );
      expect(iconButton('Zoom in'), findsNothing);
      expect(iconButton('More'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pumpBar(
        tester,
        window: const Size(600, 900),
        actions: [action('Act 1')],
      );
      expect(iconButton('Zoom in'), findsOneWidget);
      expect(iconButton('More'), findsNothing);
    });

    testWidgets('a wide but short window keeps the zoom buttons from 1200 px '
        'wide and not below', (tester) async {
      await pumpBar(
        tester,
        window: const Size(1000, 500),
        actions: [action('Act 1')],
      );
      expect(iconButton('Zoom in'), findsNothing);
      expect(iconButton('More'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pumpBar(
        tester,
        window: const Size(1440, 500),
        actions: [action('Act 1')],
      );
      expect(iconButton('Zoom in'), findsOneWidget);
      expect(iconButton('More'), findsNothing);
    });

    testWidgets('with two actions on macOS no More button shows', (
      tester,
    ) async {
      await open(
        tester,
        window: _tablet,
        actions: [action('Act 1'), action('Act 2')],
      );

      expect(iconButton('More'), findsNothing);
      expect(iconButton('Act 2'), findsOneWidget);
    });

    testWidgets('on iOS the zoom commands sit in More and not on the bar', (
      tester,
    ) async {
      await open(
        tester,
        platform: TargetPlatform.iOS,
        actions: [action('Act 1')],
      );

      expect(iconButton('Zoom in'), findsNothing);
      expect(iconButton('Zoom out'), findsNothing);
      await openMore(tester);
      expect(menuRow('Zoom in'), findsOneWidget);
      expect(menuRow('Zoom out'), findsOneWidget);
    });

    testWidgets('on a phone More shows even with no action, for the zoom '
        'rows', (tester) async {
      await open(tester, platform: TargetPlatform.android);

      expect(iconButton('More'), findsOneWidget);
      await openMore(tester);
      expect(menuRow('Zoom in'), findsOneWidget);
      expect(menuRow('Zoom out'), findsOneWidget);
    });

    testWidgets('a More row runs its action with the item in view and the '
        'viewer stays open', (tester) async {
      final received = <MediaViewerItem>[];
      await open(
        tester,
        platform: TargetPlatform.android,
        actions: [
          action('Act 1'),
          action('Act 2'),
          action('Act 3', received.add),
        ],
      );
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      state.showItem(1);
      await tester.pumpAndSettle();
      await openMore(tester);
      await tester.tap(menuRow('Act 3'));
      await tester.pumpAndSettle();

      expect(received, [widget.items[1]]);
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(isClosed(), isFalse);
    });

    testWidgets(
      'the zoom rows step the item and are disabled at their limits',
      (tester) async {
        await open(tester, platform: TargetPlatform.android);
        final zoom = tester
            .state<MediaViewerState>(find.byType(MediaViewer))
            .zoom;
        List<StratumMenuItemAction> rows() => tester
            .widget<StratumPopupMenu>(find.byType(StratumPopupMenu))
            .items
            .cast<StratumMenuItemAction>();

        expect(rows().map((row) => row.label), ['Zoom out', 'Zoom in']);
        expect(rows().map((row) => row.disabled), [true, false]);

        await openMore(tester);
        await tester.tap(menuRow('Zoom in'));
        await tester.pumpAndSettle();
        expect(zoom.scale, closeTo(1.5, 1e-6));
        expect(rows().map((row) => row.disabled), [false, false]);

        for (var i = 0; i < 6; i++) {
          zoom.zoomIn();
          await tester.pumpAndSettle();
        }
        expect(rows().map((row) => row.disabled), [false, true]);

        await openMore(tester);
        final atMax = zoom.scale;
        await tester.tap(menuRow('Zoom in'));
        await tester.pumpAndSettle();
        expect(zoom.scale, atMax);
      },
    );
  });

  group('ready actions', () {
    List<MediaViewerItem> Function(ReadyPicture) itemsWithFiles(
      List<bool> hasFile,
    ) =>
        (picture) => [
          for (final has in hasFile)
            MediaViewerItem.image(
              picture,
              file: has
                  ? MediaViewerFile.bytes(Uint8List(1), name: 'a.png')
                  : null,
            ),
        ];

    testWidgets('a ready action the item cannot take hides with no gap and no '
        'More', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([false, false]),
        actions: [
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Hidden')),
          action('Act 2'),
          action('Act 3'),
        ],
      );

      expect(iconButton('Hidden'), findsNothing);
      expect(iconButton('More'), findsNothing);
      expect(isDisabled(tester, 'Act 2'), isFalse);
      expect(isDisabled(tester, 'Act 3'), isFalse);
      double gap(Finder before, Finder after) =>
          startOf(tester, after) - tester.getTopRight(before).dx;
      expect(
        gap(iconButton('Act 2'), iconButton('Act 3')),
        gap(iconButton('Zoom in'), iconButton('Act 2')),
      );
    });

    testWidgets('a ready action the platform cannot run hides even when the '
        'item carries a file', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([true]),
        actions: [
          const MediaViewerAction.ready(
            _FakeReadyAction(label: 'Hidden', runnable: false),
          ),
          action('Act 2'),
        ],
      );

      expect(iconButton('Hidden'), findsNothing);
      expect(iconButton('Act 2'), findsOneWidget);
    });

    testWidgets('a ready action that needs no file shows on an item with '
        'none', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([false]),
        actions: [
          const MediaViewerAction.ready(
            _FakeReadyAction(label: 'Anywhere', needsFileValue: false),
          ),
        ],
      );

      expect(iconButton('Anywhere'), findsOneWidget);
    });

    testWidgets('a ready action with no label reads its built-in name', (
      tester,
    ) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([true]),
        actions: [const MediaViewerAction.ready(_FakeReadyAction())],
      );

      expect(iconButton('Download'), findsOneWidget);
    });

    testWidgets('the bar recomputes its two leading buttons from the current '
        'item after each settled page', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([true, false, true]),
        actions: [
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Save')),
          action('Act 2'),
          action('Act 3'),
          action('Act 4'),
        ],
      );
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));

      expect(iconButton('Save'), findsOneWidget);
      expect(iconButton('Act 2'), findsOneWidget);
      expect(iconButton('Act 3'), findsNothing);

      state.showItem(1);
      await tester.pumpAndSettle();
      expect(iconButton('Save'), findsNothing);
      expect(iconButton('Act 2'), findsOneWidget);
      expect(iconButton('Act 3'), findsOneWidget);
      await openMore(tester);
      expect(menuRow('Act 4'), findsOneWidget);
      expect(menuRow('Save'), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      state.showItem(2);
      await tester.pumpAndSettle();
      expect(iconButton('Save'), findsOneWidget);
      expect(iconButton('Act 3'), findsNothing);
    });

    testWidgets('a ready action runs with the item in view and the viewer '
        'stays open', (tester) async {
      final runs = <MediaViewerActionRun>[];
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([true, true]),
        actions: [
          MediaViewerAction.ready(
            _FakeReadyAction(label: 'Save', onRun: runs.add),
          ),
        ],
      );
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      state.showItem(1);
      await tester.pumpAndSettle();
      await tester.tap(iconButton('Save'));
      await tester.pumpAndSettle();

      expect(runs.map((run) => run.item), [widget.items[1]]);
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(isClosed(), isFalse);
    });

    testWidgets('a ready action pressed from the More menu runs with the item '
        'in view', (tester) async {
      final runs = <MediaViewerActionRun>[];
      await open(
        tester,
        window: _tablet,
        itemsOf: itemsWithFiles([true]),
        actions: [
          action('Act 1'),
          action('Act 2'),
          MediaViewerAction.ready(
            _FakeReadyAction(label: 'Save', onRun: runs.add),
          ),
        ],
      );
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      expect(iconButton('Save'), findsNothing);
      await openMore(tester);
      await tester.tap(menuRow('Save'));
      await tester.pumpAndSettle();

      expect(runs.map((run) => run.item), [widget.items[0]]);
      expect(isClosed(), isFalse);
    });

    testWidgets('in a compact window with every action hidden More shows only '
        'its zoom rows', (tester) async {
      await open(
        tester,
        window: _phone,
        itemsOf: itemsWithFiles([false]),
        actions: [
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Hidden')),
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Gone')),
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Away')),
        ],
      );

      expect(iconButton('Hidden'), findsNothing);
      await openMore(tester);
      expect(
        find
            .descendant(of: find.byType(MenuList), matching: find.byType(Text))
            .evaluate()
            .map((element) => (element.widget as Text).data),
        ['Zoom out', 'Zoom in'],
      );
    });
  });

  group('focus of a bar button that leaves with its item', () {
    late List<String> ran;

    setUp(() => ran = []);

    /// An image with a file, which Save takes, then one without, which hides
    /// Save.
    List<MediaViewerItem> fileThenNone(ReadyPicture picture) => [
      MediaViewerItem.image(
        picture,
        file: MediaViewerFile.bytes(Uint8List(1), name: 'a.png'),
      ),
      MediaViewerItem.image(picture),
    ];

    MediaViewerAction recorded(String label) =>
        action(label, (_) => ran.add(label));

    bool hasFocusIn(Finder owner) {
      final focused = FocusManager.instance.primaryFocus?.context;
      return focused != null &&
          find
              .ancestor(
                of: find.byElementPredicate((element) => element == focused),
                matching: owner,
              )
              .evaluate()
              .isNotEmpty;
    }

    Future<void> tabTo(WidgetTester tester, String label) async {
      for (var i = 0; i < 20 && !hasFocusIn(iconButton(label)); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(hasFocusIn(iconButton(label)), isTrue);
    }

    testWidgets('keyboard and focus: an action button that hides gives its '
        'focus to the item, and Enter runs no other action', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: fileThenNone,
        actions: [
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Save')),
          recorded('Two'),
          recorded('Three'),
        ],
      );
      await tabTo(tester, 'Save');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(iconButton('Save'), findsNothing);
      expect(hasFocusIn(find.byType(MediaViewerTopBar)), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(ran, isEmpty);
      expect(find.byType(MenuList), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(iconButton('Save'), findsOneWidget);
    });

    testWidgets('keyboard and focus: an action button that stays keeps its '
        'focus as another one hides', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: fileThenNone,
        actions: [
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Save')),
          recorded('Two'),
          recorded('Three'),
        ],
      );
      await tabTo(tester, 'Two');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(hasFocusIn(iconButton('Two')), isTrue);
    });

    testWidgets('keyboard and focus: a More button that leaves gives its '
        'focus to the item', (tester) async {
      await open(
        tester,
        window: _tablet,
        itemsOf: fileThenNone,
        actions: [
          const MediaViewerAction.ready(_FakeReadyAction(label: 'Save')),
          recorded('Two'),
          recorded('Three'),
        ],
      );
      await tabTo(tester, 'More');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(iconButton('More'), findsNothing);
      expect(hasFocusIn(find.byType(MediaViewerTopBar)), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(ran, isEmpty);
    });

    testWidgets('an open More menu closes when the item in view changes', (
      tester,
    ) async {
      await open(
        tester,
        window: _tablet,
        count: 3,
        actions: [for (var i = 1; i <= 4; i++) recorded('Act $i')],
      );
      await openMore(tester);
      expect(menuRow('Act 3'), findsOneWidget);

      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pumpAndSettle();

      expect(find.byType(MenuList), findsNothing);
    });
  });

  group('the caption', () {
    Future<void> openCaption(
      WidgetTester tester,
      String? caption, {
      Size window = _phone,
      double textScale = 1,
    }) => open(
      tester,
      window: window,
      textScale: textScale,
      captions: [caption, 'Second caption'],
    );

    final longCaption = List.filled(400, 'word').join(' ');

    Finder captionScrollable() => find.descendant(
      of: find.byType(MediaViewerCaption),
      matching: find.byType(Scrollable),
    );

    ScrollPosition captionScroll(WidgetTester tester) =>
        tester.state<ScrollableState>(captionScrollable()).position;

    Iterable<ShaderMaskLayer> masks(WidgetTester tester) =>
        tester.layers.whereType<ShaderMaskLayer>();

    /// The brightest red painted from [top] to [bottom], over the first 100 px
    /// of the text in [caption]; the text is white on a dark band.
    Future<int> ink(
      WidgetTester tester,
      String caption, {
      required double top,
      required double bottom,
    }) async {
      final left = tester.getRect(find.text(caption)).left;
      final area = Rect.fromLTRB(left, top, left + 100, bottom);
      final root = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
      var brightest = 0;
      await tester.runAsync(() async {
        final image = await root.toImage(area);
        final bytes = (await image.toByteData())!;
        for (var i = 0; i < bytes.lengthInBytes; i += 4) {
          final red = bytes.getUint8(i);
          if (red > brightest) brightest = red;
        }
        image.dispose();
      });
      return brightest;
    }

    testWidgets('shows the current item caption above the strip and none '
        'for an item without one', (tester) async {
      await openCaption(tester, 'First caption');
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));

      expect(find.text('First caption'), findsOneWidget);
      expect(
        tester.getRect(find.byType(MediaViewerCaption)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(MediaViewerStrip)).top),
      );

      state.showItem(1);
      await tester.pumpAndSettle();
      expect(find.text('First caption'), findsNothing);
      expect(find.text('Second caption'), findsOneWidget);

      state.showItem(0);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewerCaption), findsOneWidget);
    });

    testWidgets('caps its text at the theme reading width and centers it on '
        'a wide window', (tester) async {
      const window = Size(1440, 900);
      await openCaption(tester, 'A caption', window: window);
      final readWidth = StratumTheme.of(
        tester.element(find.byType(MediaViewerCaption)),
      ).layouts.maxWidthRead;
      final wide = tester.getRect(find.text('A caption'));

      expect(wide.width, closeTo(readWidth, 1));
      expect(wide.center.dx, closeTo(window.width / 2, 1));
      expect(
        tester.widget<Text>(find.text('A caption')).textAlign,
        isNot(TextAlign.center),
      );
    });

    testWidgets('fills the band minus the padding on a phone', (tester) async {
      await openCaption(tester, 'A caption');
      final band = tester.getRect(find.byType(MediaViewerCaption)).width;
      final gap = StratumTheme.of(
        tester.element(find.byType(MediaViewerCaption)),
      ).space.md;
      expect(tester.getRect(find.text('A caption')).width, band - 2 * gap);
    });

    testWidgets('the strip keeps its place and its focused thumbnail when '
        'the caption comes and goes', (tester) async {
      await open(tester, captions: ['First caption', null, 'Third caption']);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final strip = tester.state(find.byType(MediaViewerStrip));
      final thumbnail = find
          .descendant(
            of: find
                .descendant(
                  of: find.byType(MediaViewerStrip),
                  matching: find.byType(StratumInkWell),
                )
                .at(1),
            matching: find.byType(DecoratedBox),
          )
          .last;
      Focus.of(tester.element(thumbnail)).requestFocus();
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus;
      expect(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byElementPredicate(
            (element) => identical(element, focused?.context),
          ),
        ),
        findsOneWidget,
      );

      state.showItem(1);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(MediaViewerStrip)), same(strip));
      expect(FocusManager.instance.primaryFocus, same(focused));

      state.showItem(2);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(MediaViewerStrip)), same(strip));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('draws no caption for an empty caption', (tester) async {
      await open(tester, captions: ['', '']);

      expect(find.byType(MediaViewerCaption), findsNothing);
    });

    testWidgets('draws no caption for items without one', (tester) async {
      await open(tester, captions: [null, null]);

      expect(find.byType(MediaViewerCaption), findsNothing);
    });

    testWidgets('grows with the text scale', (tester) async {
      await openCaption(tester, 'A caption');
      final plain = tester.getSize(find.text('A caption')).height;

      await tester.pumpWidget(const SizedBox());
      await openCaption(tester, 'A caption', textScale: 2);
      final doubled = tester.getSize(find.text('A caption')).height;

      expect(doubled, greaterThan(plain));
    });

    testWidgets('scrolls once taller than 200 px on a tall viewer', (
      tester,
    ) async {
      final long = longCaption;
      await openCaption(tester, 'Short');
      final scrollable = find.descendant(
        of: find.byType(MediaViewerCaption),
        matching: find.byType(Scrollable),
      );
      expect(
        tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
        0,
      );

      await tester.pumpWidget(const SizedBox());
      await openCaption(tester, long);

      expect(
        tester.getSize(find.byType(MediaViewerCaption)).height,
        closeTo(200, 0.01),
      );
      expect(
        tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
        greaterThan(0),
      );
    });

    testWidgets('takes at most one third of a low viewer', (tester) async {
      const window = Size(844, 390);
      await openCaption(tester, longCaption, window: window);

      expect(
        tester.getSize(find.byType(MediaViewerCaption)).height,
        closeTo(window.height / 3, 0.01),
      );
    });

    testWidgets('a caption that fits paints no mask', (tester) async {
      await openCaption(tester, 'A caption');

      expect(masks(tester), isEmpty);
    });

    testWidgets('fades its bottom while text is hidden below', (tester) async {
      await openCaption(tester, longCaption);
      final box = tester.getRect(captionScrollable());

      expect(masks(tester), hasLength(1));
      expect(
        await ink(tester, longCaption, top: box.top + 40, bottom: box.top + 80),
        greaterThan(230),
      );
      expect(
        await ink(
          tester,
          longCaption,
          top: box.bottom - 10,
          bottom: box.bottom,
        ),
        inExclusiveRange(30, 140),
      );
    });

    testWidgets('the fade shrinks to the length still hidden and leaves the '
        'last line at full strength', (tester) async {
      await openCaption(tester, longCaption);
      final box = tester.getRect(captionScrollable());
      final scroll = captionScroll(tester);

      scroll.jumpTo(scroll.maxScrollExtent - 8);
      await tester.pump();
      expect(
        await ink(
          tester,
          longCaption,
          top: box.bottom - 30,
          bottom: box.bottom - 10,
        ),
        greaterThan(230),
      );

      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pump();
      final textBottom = tester.getRect(find.text(longCaption)).bottom;
      expect(masks(tester), isEmpty);
      expect(
        await ink(
          tester,
          longCaption,
          top: textBottom - 14,
          bottom: textBottom,
        ),
        greaterThan(230),
      );
    });

    testWidgets('the fade follows a change of item', (tester) async {
      await openCaption(tester, longCaption);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      expect(masks(tester), hasLength(1));

      state.showItem(1);
      await tester.pumpAndSettle();
      expect(masks(tester), isEmpty);

      state.showItem(0);
      await tester.pumpAndSettle();
      expect(masks(tester), hasLength(1));
    });

    testWidgets('the fade follows a window resize', (tester) async {
      final lines = List.filled(7, 'word').join('\n');
      await openCaption(tester, lines);
      expect(masks(tester), isEmpty);

      tester.view.physicalSize = const Size(390, 390);
      await tester.pump();
      await tester.pump();
      expect(masks(tester), hasLength(1));

      tester.view.physicalSize = _phone;
      await tester.pump();
      await tester.pump();
      expect(masks(tester), isEmpty);
    });

    testWidgets('alone at the bottom, a long caption scrolls through the '
        'safe area to the edge of the screen', (tester) async {
      final long = List.filled(400, 'word').join(' ');
      await open(
        tester,
        count: 1,
        captions: [long],
        viewPadding: const EdgeInsets.only(bottom: 34),
      );
      final scrollable = find.descendant(
        of: find.byType(MediaViewerCaption),
        matching: find.byType(Scrollable),
      );
      expect(tester.getSize(scrollable).height, closeTo(200 + 34, 0.01));
      expect(tester.getRect(scrollable).bottom, _phone.height);
      // The fade starts 32 px above the safe area and ends at the edge.
      expect(
        await ink(
          tester,
          long,
          top: _phone.height - 44,
          bottom: _phone.height - 34,
        ),
        inExclusiveRange(30, 200),
      );

      final scroll = tester.state<ScrollableState>(scrollable).position;
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pump();

      expect(
        tester.getRect(find.text(long)).bottom,
        lessThanOrEqualTo(_phone.height - 34),
      );
    });

    testWidgets('a very long caption on a small phone at twice the text size '
        'overflows nothing and leaves the strip reachable', (tester) async {
      final long = List.filled(600, 'word').join(' ');
      await openCaption(tester, long, window: _smallPhone, textScale: 2);

      expect(tester.takeException(), isNull);
      final captionBottom = tester
          .getRect(find.byType(MediaViewerCaption))
          .bottom;
      final strip = tester.getRect(find.byType(MediaViewerStrip));
      expect(captionBottom, lessThanOrEqualTo(strip.top));
      expect(strip.bottom, lessThanOrEqualTo(_smallPhone.height));
      expect(find.byType(MediaViewerStrip).hitTestable(), findsOneWidget);
    });
  });

  group('the viewer strings', () {
    testWidgets('read the built-in English entries with no string passed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, window: _tablet, initialIndex: 1);

      expect(find.bySemanticsLabel('Media viewer'), findsOneWidget);
      expect(iconButton('Zoom in'), findsOneWidget);
      expect(iconButton('Zoom out'), findsOneWidget);
      expect(iconButton('Next'), findsOneWidget);
      expect(iconButton('Previous'), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('2 of 10'), findsOneWidget);
      expect(find.bySemanticsLabel('Video 2 of 10'), findsWidgets);
      handle.dispose();
    });

    testWidgets('read the built-in Thai entries in a Thai app', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        window: _tablet,
        initialIndex: 1,
        locale: const Locale('th'),
      );

      expect(find.bySemanticsLabel('ตัวดูรูป วิดีโอ และไฟล์'), findsOneWidget);
      expect(iconButton('ซูมเข้า'), findsOneWidget);
      expect(iconButton('ซูมออก'), findsOneWidget);
      expect(iconButton('ถัดไป'), findsOneWidget);
      expect(iconButton('ก่อนหน้า'), findsOneWidget);
      expect(find.text('วิดีโอ'), findsOneWidget);
      expect(find.text('2 จาก 10'), findsOneWidget);
      expect(find.bySemanticsLabel('วิดีโอที่ 2 จาก 10'), findsWidgets);
      handle.dispose();
    });

    testWidgets('the More label reads English and Thai and takes an override', (
      tester,
    ) async {
      await open(tester, platform: TargetPlatform.android);
      expect(iconButton('More'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await open(
        tester,
        platform: TargetPlatform.android,
        locale: const Locale('th'),
      );
      expect(iconButton('เพิ่มเติม'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await open(tester, platform: TargetPlatform.android, moreLabel: 'Extra');
      expect(iconButton('Extra'), findsOneWidget);
      expect(iconButton('More'), findsNothing);
    });

    testWidgets('the name argument replaces the route name', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, semanticLabel: 'Holiday photos');

      expect(find.bySemanticsLabel('Holiday photos'), findsOneWidget);
      expect(find.bySemanticsLabel('Media viewer'), findsNothing);
      handle.dispose();
    });

    testWidgets('the zoom in argument replaces the zoom in name', (
      tester,
    ) async {
      await open(tester, window: _tablet, zoomInLabel: 'Bigger');

      expect(iconButton('Bigger'), findsOneWidget);
      expect(iconButton('Zoom in'), findsNothing);
    });

    testWidgets('the zoom out argument replaces the zoom out name', (
      tester,
    ) async {
      await open(tester, window: _tablet, zoomOutLabel: 'Smaller');

      expect(iconButton('Smaller'), findsOneWidget);
      expect(iconButton('Zoom out'), findsNothing);
    });

    testWidgets('the next argument replaces the next name', (tester) async {
      await open(tester, nextLabel: 'Forward');

      expect(iconButton('Forward'), findsOneWidget);
      expect(iconButton('Next'), findsNothing);
    });

    testWidgets('the previous argument replaces the previous name', (
      tester,
    ) async {
      await open(tester, initialIndex: 1, previousLabel: 'Back');

      expect(iconButton('Back'), findsOneWidget);
      expect(iconButton('Previous'), findsNothing);
    });

    testWidgets('the video badge argument replaces the badge text', (
      tester,
    ) async {
      await open(tester, initialIndex: 1, videoBadgeLabel: 'Clip');

      expect(find.text('Clip'), findsOneWidget);
      expect(find.text('Video'), findsNothing);
    });

    testWidgets('the position builder gets the one-based place, the count, '
        'and the item, and its text is the counter and the item label', (
      tester,
    ) async {
      final places = <String>[];
      final seen = <MediaViewerItem>[];
      await open(
        tester,
        initialIndex: 2,
        positionLabelBuilder: (position, count, item) {
          places.add('$position/$count');
          seen.add(item);
          return 'Place $position/$count';
        },
      );
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      expect(find.text('Place 3/10'), findsOneWidget);
      expect(places, contains('3/10'));
      expect(seen, contains(widget.items[2]));
      final handle = tester.ensureSemantics();
      expect(
        tester
            .getSemantics(
              find.descendant(
                of: find.byKey(const ValueKey(2)),
                matching: find.byType(MediaViewerPage),
              ),
            )
            .label,
        'Place 3/10',
      );
      handle.dispose();
    });
  });

  group('the file strings', () {
    /// Three items whose last is a file item with no cover and no label.
    List<MediaViewerItem> withFile(ReadyPicture picture) => [
      MediaViewerItem.image(picture),
      MediaViewerItem.image(picture),
      MediaViewerItem.file(
        MediaViewerFile.bytes(Uint8List(0), name: 'notes.txt'),
      ),
    ];

    Finder pageAt(int index) => find.descendant(
      of: find.byKey(ValueKey(index)),
      matching: find.byType(MediaViewerPage),
    );

    testWidgets('a file item with no label reads the built-in file position '
        'phrase', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, itemsOf: withFile);
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(2);
      await tester.pumpAndSettle();

      expect(tester.getSemantics(pageAt(2)).label, 'File 3 of 3');
      handle.dispose();
    });

    Finder stripName(String label) => find.descendant(
      of: find.byType(MediaViewerStrip),
      matching: find.bySemanticsLabel(label),
    );

    testWidgets('a file item with no label names its strip thumbnail with the '
        'built-in file phrase', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, itemsOf: withFile);

      expect(stripName('File 3 of 3'), findsOneWidget);
      expect(stripName('Image 3 of 3'), findsNothing);
      handle.dispose();
    });

    testWidgets('a position formatter receives a file item', (tester) async {
      final handle = tester.ensureSemantics();
      final seen = <MediaViewerItem>[];
      await open(
        tester,
        itemsOf: withFile,
        initialIndex: 2,
        positionLabelBuilder: (position, count, item) {
          seen.add(item);
          return 'Place $position/$count';
        },
      );
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      expect(seen, contains(widget.items[2]));
      expect(find.text('Place 3/3'), findsOneWidget);
      expect(stripName('Place 3/3'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('each new string param reaches the viewer state in place of '
        'its labels lookup', (tester) async {
      await open(tester);
      var state = tester.state<MediaViewerState>(find.byType(MediaViewer));

      expect(state.savedLabel, 'Saved');
      expect(state.copiedLabel, 'Copied');
      expect(state.noAppLabel, 'No app opens this file');
      expect(state.actionFailedLabel('Copy'), 'Copy failed. Try again.');
      expect(state.emptyFileLabel, 'Empty file');
      expect(
        state.tooLongLabel,
        'Showing the start only. This file is too long to show in full.',
      );
      expect(state.cannotPreviewLabel, 'Cannot preview');
      expect(state.openWithLabel, 'Open with');
      expect(state.retryLabel, 'Retry');
      expect(state.pdfPageLabel(2, 5), 'Page 2 of 5');

      await tester.pumpWidget(const SizedBox());
      await open(
        tester,
        savedLabel: 'Stored',
        copiedLabel: 'Taken',
        noAppLabel: 'Nothing opens it',
        actionFailedLabelBuilder: (action) => 'No $action',
        emptyFileLabel: 'Blank',
        tooLongLabel: 'Cut short',
        cannotPreviewLabel: 'No preview',
        openWithLabel: 'Pick an app',
        retryLabel: 'Again',
        pdfPageLabelBuilder: (page, count) => 'Sheet $page/$count',
      );
      state = tester.state<MediaViewerState>(find.byType(MediaViewer));

      expect(state.savedLabel, 'Stored');
      expect(state.copiedLabel, 'Taken');
      expect(state.noAppLabel, 'Nothing opens it');
      expect(state.actionFailedLabel('Copy'), 'No Copy');
      expect(state.emptyFileLabel, 'Blank');
      expect(state.tooLongLabel, 'Cut short');
      expect(state.cannotPreviewLabel, 'No preview');
      expect(state.openWithLabel, 'Pick an app');
      expect(state.retryLabel, 'Again');
      expect(state.pdfPageLabel(2, 5), 'Sheet 2/5');
    });
  });

  group('the side buttons', () {
    testWidgets('stand at half the height of the viewer where the top inset is '
        'larger than the bottom one', (tester) async {
      await open(
        tester,
        initialIndex: 1,
        viewPadding: const EdgeInsets.only(top: 59, bottom: 34),
      );

      for (final label in ['Previous', 'Next']) {
        expect(
          tester.getCenter(iconButton(label)).dy,
          closeTo(_phone.height / 2, 0.01),
          reason: label,
        );
      }
    });

    const sideways = Size(844, 390);
    const sidewaysInsets = EdgeInsets.fromLTRB(47, 0, 47, 21);
    final longCaptions = List.filled(10, List.filled(400, 'word').join(' '));

    testWidgets('on a phone on its side, stand at the same half height with '
        'and without a long caption', (tester) async {
      for (final captions in [null, longCaptions]) {
        await tester.pumpWidget(const SizedBox());
        await open(
          tester,
          window: sideways,
          viewPadding: sidewaysInsets,
          initialIndex: 1,
          captions: captions,
        );

        expect(
          tester.getCenter(iconButton('Next')).dy,
          closeTo(sideways.height / 2, 0.01),
          reason: captions == null ? 'no caption' : 'long caption',
        );
      }
    });

    testWidgets('where the bottom band reaches them, a press on the lower half '
        'of one still pages', (tester) async {
      await open(
        tester,
        window: sideways,
        viewPadding: sidewaysInsets,
        initialIndex: 1,
        captions: longCaptions,
      );
      final button = tester.getRect(iconButton('Next'));
      final press = button.center + const Offset(0, 16);
      expect(
        tester.getRect(find.byType(MediaViewerBand).last).contains(press),
        isTrue,
      );

      await showSides(tester, iconButton('Next'));
      await showSides(tester, iconButton('Next'));
      await tester.tapAt(press);
      await tester.pumpAndSettle();

      expect(viewerOf(tester).index, 2);
    });
  });

  group('the translucent bands', () {
    Rect bandRect(WidgetTester tester, int index) =>
        tester.getRect(find.byType(MediaViewerBand).at(index));

    testWidgets('with a 47 px top inset the top band runs from the top edge '
        'to the bottom of the top bar', (tester) async {
      await open(tester, viewPadding: const EdgeInsets.only(top: 47));

      final band = bandRect(tester, 0);
      final bar = tester.getRect(find.byType(MediaViewerTopBar));
      expect(band.top, 0);
      expect(band.left, 0);
      expect(band.right, _phone.width);
      expect(band.bottom, closeTo(bar.bottom, 0.01));
    });

    testWidgets('at twice the text size with a long title the top band still '
        'reaches the bottom of the top bar', (tester) async {
      await open(
        tester,
        textScale: 2,
        titles: List.filled(10, 'A very long title that wraps over lines'),
      );

      final band = bandRect(tester, 0);
      final bar = tester.getRect(find.byType(MediaViewerTopBar));
      expect(bar.height, greaterThan(72));
      expect(band.top, 0);
      expect(band.bottom, closeTo(bar.bottom, 0.01));
    });

    testWidgets('with a 34 px bottom inset the bottom band runs from the top '
        'of the caption to the bottom edge', (tester) async {
      await open(
        tester,
        viewPadding: const EdgeInsets.only(bottom: 34),
        captions: List.filled(10, 'A caption'),
      );

      final band = bandRect(tester, 1);
      final caption = tester.getRect(find.byType(MediaViewerCaption));
      expect(band.top, closeTo(caption.top, 0.01));
      expect(band.bottom, _phone.height);
      expect(band.left, 0);
      expect(band.right, _phone.width);
    });

    testWidgets('the strip scrolls to both edges of the screen past a notch at '
        'its side, and centers its thumbnail between the insets', (
      tester,
    ) async {
      const window = Size(844, 390);
      await open(
        tester,
        window: window,
        count: 60,
        viewPadding: const EdgeInsets.only(left: 47, right: 21, bottom: 21),
      );
      final scrollable = find.descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(Scrollable),
      );
      expect(tester.getRect(scrollable).left, 0);
      expect(tester.getRect(scrollable).right, window.width);

      final middle = (47 + window.width - 21) / 2;
      for (final index in [0, 30, 59]) {
        tester
            .state<MediaViewerState>(find.byType(MediaViewer))
            .showItem(index);
        await tester.pumpAndSettle();

        final places = find
            .descendant(of: scrollable, matching: find.byType(StratumInkWell))
            .evaluate()
            .map((thumbnail) => tester.getRect(find.byWidget(thumbnail.widget)))
            .toList();
        final centered = places.where(
          (place) => (place.center.dx - middle).abs() < 0.5,
        );
        expect(centered, hasLength(1), reason: '$index');
      }
    });

    testWidgets('the title block and the caption take a 44 px top and a 34 px '
        'bottom inset once', (tester) async {
      await open(
        tester,
        viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
        titles: List.filled(10, 'Lake holiday'),
        captions: List.filled(10, 'A caption'),
      );

      final titleBox = find.descendant(
        of: find.byType(MediaViewerTopBar),
        matching: find.byType(MediaViewerScrollBox),
      );
      final captionBox = find.descendant(
        of: find.byType(MediaViewerCaption),
        matching: find.byType(MediaViewerScrollBox),
      );
      // The bar's padding, which its buttons keep too.
      final bar = tester.getSize(find.byType(MediaViewerTopBar)).height;
      final button = find.ancestor(
        of: find.byType(StratumBackButton),
        matching: find.byType(TapTargetPadding),
      );
      expect(
        tester.getSize(titleBox).height -
            tester.getSize(find.text('Lake holiday')).height,
        closeTo(bar - tester.getSize(button.first).height, 0.01),
      );
      final captionGap =
          StratumTheme.of(tester.element(find.byType(MediaViewerCaption)))
              .space
              .md *
          2;
      expect(
        tester.getSize(captionBox).height,
        closeTo(
          tester.getSize(find.text('A caption')).height + captionGap,
          0.01,
        ),
      );
    });

    testWidgets('with no caption the bottom band starts at the top of the '
        'strip', (tester) async {
      await open(tester, viewPadding: const EdgeInsets.only(bottom: 34));

      expect(
        bandRect(tester, 1).top,
        closeTo(tester.getRect(find.byType(MediaViewerStrip)).top, 0.01),
      );
    });

    testWidgets('with left, right, and bottom insets every control stays '
        'inside them, and the strip above the bottom one', (tester) async {
      const insets = EdgeInsets.only(left: 30, right: 20, bottom: 34);
      await open(
        tester,
        viewPadding: insets,
        initialIndex: 1,
        captions: List.filled(10, 'A caption'),
        actions: [action('Share')],
      );

      final safe = Rect.fromLTRB(
        insets.left,
        0,
        _phone.width - insets.right,
        _phone.height - insets.bottom,
      );
      for (final finder in [
        find.byType(StratumBackButton),
        iconButton('Share'),
        find.text('2 of 10'),
        find.byType(MediaViewerCaption),
        iconButton('Previous'),
        iconButton('Next'),
      ]) {
        final rect = tester.getRect(finder);
        expect(rect.left, greaterThanOrEqualTo(safe.left), reason: '$finder');
        expect(rect.right, lessThanOrEqualTo(safe.right), reason: '$finder');
        expect(rect.bottom, lessThanOrEqualTo(safe.bottom), reason: '$finder');
      }
      expect(
        tester.getRect(find.byType(MediaViewerStrip)).bottom,
        lessThanOrEqualTo(safe.bottom),
      );
    });

    testWidgets('a single item with no caption draws no bottom band', (
      tester,
    ) async {
      await open(tester, count: 1);

      expect(find.byType(MediaViewerBand), findsOneWidget);
    });

    testWidgets('a band is drawn in the 60% black of the theme', (
      tester,
    ) async {
      await open(tester, count: 1);

      final fill = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(MediaViewerBand),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(
        fill.color,
        StratumTheme.of(tester.element(find.byType(MediaViewerBand)))
            .transparent
            .black
            .p60,
      );
    });

    testWidgets('the counter keeps its pill in the 80% black of the theme', (
      tester,
    ) async {
      await open(tester);

      final pill = tester.widget<ContainerLayout>(
        find
            .ancestor(
              of: find.text('1 of 10'),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      expect(
        pill.style!.backgroundColor,
        StratumTheme.of(tester.element(find.text('1 of 10')))
            .transparent
            .black
            .p80,
      );
    });

    testWidgets('the counter sits in a pill of the band color, centered on the '
        "viewer's axis", (tester) async {
      await open(tester);

      final pill = find.ancestor(
        of: find.text('1 of 10'),
        matching: find.byType(ContainerLayout),
      );
      final box = tester.widget<ContainerLayout>(pill.first);
      expect(
        box.style?.backgroundColor,
        StratumTheme.of(tester.element(find.byType(MediaViewerCounter)))
            .transparent
            .black
            .p80,
      );
      final rect = tester.getRect(pill.first);
      expect(rect.center.dx, closeTo(_phone.width / 2, 0.01));
      expect(rect.width, lessThan(_phone.width / 2));
    });

    testWidgets('the pill sits a small gap under the top band and pads its '
        'text by the extra-small gap above and below', (tester) async {
      await open(tester);

      final pill = tester.getRect(
        find
            .ancestor(
              of: find.text('1 of 10'),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      final band = tester.getRect(find.byType(MediaViewerBand).first);
      final space = StratumTheme.of(
        tester.element(find.byType(MediaViewerCounter)),
      ).space;
      expect(pill.top - band.bottom, closeTo(space.sm, 0.01));
      expect(
        pill.height,
        closeTo(
          tester.getSize(find.text('1 of 10')).height + 2 * space.xs2,
          0.01,
        ),
      );
    });
  });

  group('under right-to-left text', () {
    testWidgets('the previous button sits at the right edge and the next at '
        'the left, each the page-space-half token from it', (tester) async {
      await open(tester, locale: const Locale('ar'), initialIndex: 1);

      final token = StratumTheme.of(
        tester.element(find.byType(MediaViewerTopBar)),
      ).space.pageSpaceHalf;
      expect(
        drawnOf(tester, iconButton('Previous')).right,
        closeTo(_phone.width - token, 0.01),
      );
      expect(drawnOf(tester, iconButton('Next')).left, closeTo(token, 0.01));
    });

    testWidgets('the counter pill stays centered on the viewer, narrower '
        'than half of it', (tester) async {
      await open(tester, locale: const Locale('ar'));

      final pill = tester.getRect(
        find
            .descendant(
              of: find.byType(MediaViewerCounter),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      expect(pill.center.dx, closeTo(_phone.width / 2, 0.01));
      expect(pill.width, lessThan(_phone.width / 2));
    });

    testWidgets('the caption box stays centered on a wide window and its '
        'text starts at the right', (tester) async {
      const window = Size(1440, 900);
      await open(
        tester,
        window: window,
        locale: const Locale('ar'),
        captions: ['A caption', 'Second caption'],
      );

      final text = tester.getRect(find.text('A caption'));
      expect(text.center.dx, closeTo(window.width / 2, 1));
      expect(text.width, lessThan(window.width));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('A caption'),
      );
      final line = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 9),
          )
          .first;
      expect(line.right, closeTo(paragraph.size.width, 0.01));
    });
  });

  testWidgets('at 3.2x text on a landscape phone with every row at its '
      'limit the viewer overflows nothing and the top band stays within a '
      'quarter of the window', (tester) async {
    const window = Size(844, 390);
    final longCaption = List.filled(600, 'word').join(' ');
    await open(
      tester,
      window: window,
      textScale: 3.2,
      platform: TargetPlatform.android,
      captions: [for (var i = 0; i < 10; i++) longCaption],
      titles: [for (var i = 0; i < 10; i++) List.filled(40, 'title').join(' ')],
      subtitles: [for (var i = 0; i < 10; i++) 'A long subtitle wraps'],
      actions: [for (var i = 1; i <= 5; i++) action('Act $i')],
    );

    expect(tester.takeException(), isNull);
    expect(_titleScroll(tester).maxScrollExtent, greaterThan(0));
    expect(
      tester.getRect(find.byType(MediaViewerBand).first).height,
      lessThanOrEqualTo(window.height * 0.25 + 0.01),
    );
  });
}

class _FakeReadyAction extends MediaViewerReadyAction {
  const new({
    super.label,
    this.runnable = true,
    this.needsFileValue = true,
    this.onRun,
  });

  final bool runnable;
  final bool needsFileValue;
  final void Function(MediaViewerActionRun run)? onRun;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.download;

  @override
  IconData get icon => PhosphorIconsRegular.downloadSimple;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerDownload;

  @override
  bool get needsFile => needsFileValue;

  @override
  bool canRun(MediaViewerItem item) => runnable;

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    onRun?.call(run);
    return const MediaViewerActionOutcome.done();
  }
}
