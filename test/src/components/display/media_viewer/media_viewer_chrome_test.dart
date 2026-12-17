import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _phone = Size(390, 844);
const Size _smallPhone = Size(360, 640);
final GlobalKey _openerKey = GlobalKey();

void main() {
  late List<ReadyPicture> pictures;
  late bool Function() isClosed;

  Future<void> open(
    WidgetTester tester, {
    int count = 10,
    int initialIndex = 0,
    List<String?>? captions,
    List<MediaViewerAction> actions = const [],
    Locale locale = const Locale('en'),
    Size window = _phone,
    double textScale = 1,
    String? semanticLabel,
    String? zoomInLabel,
    String? zoomOutLabel,
    String? nextLabel,
    String? previousLabel,
    String? videoBadgeLabel,
    String Function(int position, int count, MediaViewerItem item)?
    positionLabelBuilder,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      pictures = [ReadyPicture(await createTestImage(width: 64, height: 48))];
    });
    String? captionOf(int i) =>
        captions != null && i < captions.length ? captions[i] : null;
    final list = [
      for (var i = 0; i < (captions?.length ?? count); i++)
        if (i == 1)
          MediaViewerItem.video(pictures[0], caption: captionOf(i))
        else
          MediaViewerItem.image(pictures[0], caption: captionOf(i)),
    ];
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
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
        videoBadgeLabel: videoBadgeLabel,
        positionLabelBuilder: positionLabelBuilder,
      ).whenComplete(() => closed = true),
    );
    await tester.pumpAndSettle();
  }

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  bool isDisabled(WidgetTester tester, String label) =>
      tester.widget<StratumIconButton>(iconButton(label)).disabled;

  double startOf(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dx;

  MediaViewerAction action(
    String label, [
    void Function(MediaViewerItem)? run,
  ]) => MediaViewerAction(
    icon: PhosphorIconsRegular.shareNetwork,
    label: label,
    onPressed: run ?? (_) {},
  );

  group('the top bar', () {
    testWidgets('lists close, the counter, zoom out, zoom in, then each '
        'action in order', (tester) async {
      await open(
        tester,
        initialIndex: 2,
        actions: [action('Save'), action('Share')],
      );

      final order = [
        startOf(tester, find.byType(StratumCloseButton)),
        startOf(tester, find.text('3 of 10')),
        startOf(tester, iconButton('Zoom out')),
        startOf(tester, iconButton('Zoom in')),
        startOf(tester, iconButton('Save')),
        startOf(tester, iconButton('Share')),
      ];
      expect(order, [...order]..sort());
      expect(order.toSet(), hasLength(order.length));
    });

    testWidgets('draws no counter for a single item', (tester) async {
      await open(tester, count: 1);

      expect(find.textContaining(' of '), findsNothing);
      expect(find.byType(StratumCloseButton), findsOneWidget);
    });

    testWidgets('with a single item, zoom in, zoom out, and close still work', (
      tester,
    ) async {
      await open(tester, count: 1);
      final zoom = tester
          .state<MediaViewerState>(find.byType(MediaViewer))
          .zoom;

      await tester.tap(iconButton('Zoom in'));
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1.5, 1e-6));

      await tester.tap(iconButton('Zoom out'));
      await tester.pumpAndSettle();
      expect(zoom.scale, 1);

      await tester.tap(find.byType(StratumCloseButton));
      await tester.pumpAndSettle();
      expect(isClosed(), isTrue);
      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('disables zoom out at 1x and zoom in at 4x', (tester) async {
      await open(tester);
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
      await open(tester);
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
      expect(rebuilt, isNot(contains(StratumCloseButton)));
    });

    testWidgets('the close button closes the viewer', (tester) async {
      await open(tester);

      await tester.tap(find.byType(StratumCloseButton));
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
        'one stays reachable', (tester) async {
      final pressed = <String>[];
      await open(
        tester,
        window: _smallPhone,
        actions: [
          for (var i = 1; i <= 5; i++)
            action('Act $i', (_) => pressed.add('Act $i')),
        ],
      );
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(iconButton('Act 5'));
      await tester.pumpAndSettle();
      await tester.tap(iconButton('Act 5'));
      await tester.pumpAndSettle();

      expect(pressed, ['Act 5']);
      expect(isDisabled(tester, 'Zoom in'), isFalse);
      expect(find.byType(StratumCloseButton).hitTestable(), findsOneWidget);
    });

    testWidgets('the counter keeps its text on one line beside five actions '
        'on a 360 px phone', (tester) async {
      await open(
        tester,
        window: _smallPhone,
        actions: [for (var i = 1; i <= 5; i++) action('Act $i')],
      );

      final counter = tester.renderObject<RenderParagraph>(
        find.text('1 of 10'),
      );
      final line = counter.getMaxIntrinsicWidth(double.infinity);
      expect(counter.size.width, greaterThanOrEqualTo(line));
      expect(counter.didExceedMaxLines, isFalse);
      expect(
        counter.size.height,
        counter.getMinIntrinsicHeight(double.infinity),
      );
    });

    testWidgets('target size: every chrome button meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, actions: [action('Save')]);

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

    testWidgets('scrolls once taller than one third of the viewer', (
      tester,
    ) async {
      final long = List.filled(400, 'word').join(' ');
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
        closeTo(_phone.height / 3, 1),
      );
      expect(
        tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
        greaterThan(0),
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
      await open(tester, initialIndex: 1);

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
      await open(tester, initialIndex: 1, locale: const Locale('th'));

      expect(find.bySemanticsLabel('ตัวดูรูปและวิดีโอ'), findsOneWidget);
      expect(iconButton('ซูมเข้า'), findsOneWidget);
      expect(iconButton('ซูมออก'), findsOneWidget);
      expect(iconButton('ถัดไป'), findsOneWidget);
      expect(iconButton('ก่อนหน้า'), findsOneWidget);
      expect(find.text('วิดีโอ'), findsOneWidget);
      expect(find.text('2 จาก 10'), findsOneWidget);
      expect(find.bySemanticsLabel('วิดีโอที่ 2 จาก 10'), findsWidgets);
      handle.dispose();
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
      await open(tester, zoomInLabel: 'Bigger');

      expect(iconButton('Bigger'), findsOneWidget);
      expect(iconButton('Zoom in'), findsNothing);
    });

    testWidgets('the zoom out argument replaces the zoom out name', (
      tester,
    ) async {
      await open(tester, zoomOutLabel: 'Smaller');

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
        tester.getSemantics(find.byKey(const ValueKey(2))).label,
        'Place 3/10',
      );
      handle.dispose();
    });
  });
}
