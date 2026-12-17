import 'dart:async' show unawaited;

import 'package:flutter/rendering.dart'
    show RenderOpacity, RenderRepaintBoundary;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _window = Size(400, 800);
const Duration _rest = Duration(milliseconds: 400);

void main() {
  late List<ReadyPicture> pictures;

  Future<void> pumpViewer(
    WidgetTester tester, {
    bool reduceMotion = false,
    bool canPop = true,
  }) async {
    tester.view.physicalSize = _window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final made = <ReadyPicture>[];
    await tester.runAsync(() async {
      for (var i = 0; i < 2; i++) {
        made.add(ReadyPicture(await createTestImage(width: 64, height: 48)));
      }
    });
    pictures = made;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.dark,
            child: child!,
          ),
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              final items = [
                for (final picture in pictures) MediaViewerItem.image(picture),
              ];
              if (canPop) {
                unawaited(showMediaViewer(context, items: items));
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PopScope(
                      canPop: false,
                      child: MediaViewer(items: items),
                    ),
                  ),
                );
              }
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Finder itemInView() => find.byWidgetPredicate(
    (widget) => widget is MediaViewerPage && widget.position == 1,
  );

  MediaViewerDismissState dismissOf(WidgetTester tester) =>
      tester.state<MediaViewerDismissState>(find.byType(MediaViewerDismiss));

  double groundOpacity(WidgetTester tester) {
    final ground = tester.widget<ContainerLayout>(
      find
          .descendant(
            of: find.byType(MediaViewerDismiss),
            matching: find.byType(ContainerLayout),
          )
          .first,
    );
    return ground.style!.backgroundColor!.a;
  }

  Future<TestGesture> dragBy(WidgetTester tester, double dy) async {
    final gesture = await tester.startGesture(tester.getCenter(itemInView()));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, dy / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    return gesture;
  }

  group('drag the item to close', () {
    testWidgets(
      'the item follows the finger, the background fades, and a release past '
      'a sixth of the height closes the viewer',
      (tester) async {
        await pumpViewer(tester);
        final start = tester.getCenter(itemInView()).dy;

        final gesture = await dragBy(tester, -240);

        expect(tester.getCenter(itemInView()).dy, lessThan(start - 150));
        expect(groundOpacity(tester), lessThan(1));

        await gesture.up();
        await tester.pumpAndSettle();

        expect(find.byType(MediaViewer), findsNothing);
      },
    );

    testWidgets('a drag fades the controls without repainting them', (
      tester,
    ) async {
      await pumpViewer(tester);
      final opacity = find.descendant(
        of: find.byType(MediaViewerDismiss),
        matching: find.byType(Opacity),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find
            .descendant(of: opacity, matching: find.byType(RepaintBoundary))
            .first,
      );
      expect(boundary.parent, isA<RenderOpacity>());
      final paints =
          boundary.debugSymmetricPaintCount +
          boundary.debugAsymmetricPaintCount;

      final gesture = await dragBy(tester, 60);

      expect(groundOpacity(tester), lessThan(1));
      expect(
        boundary.debugSymmetricPaintCount + boundary.debugAsymmetricPaintCount,
        paints,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a downward drag past a sixth of the height closes it too', (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await dragBy(tester, 240);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a vertical fling closes the viewer after a short drag', (
      tester,
    ) async {
      await pumpViewer(tester);

      await tester.fling(itemInView(), const Offset(0, -60), 1500);
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets(
      'a release short of a sixth of the height settles the item back and '
      'returns the background',
      (tester) async {
        await pumpViewer(tester);
        final start = tester.getCenter(itemInView()).dy;

        final gesture = await dragBy(tester, -100);
        expect(tester.getCenter(itemInView()).dy, lessThan(start - 40));
        expect(groundOpacity(tester), lessThan(1));
        await tester.pump(_rest);
        final released = dismissOf(tester).offset.value;
        await gesture.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));

        expect(dismissOf(tester).offset.value.abs(), greaterThan(0));
        expect(dismissOf(tester).offset.value.abs(), lessThan(released.abs()));
        await tester.pumpAndSettle();

        expect(find.byType(MediaViewer), findsOneWidget);
        expect(tester.getCenter(itemInView()).dy, closeTo(start, 0.5));
        expect(groundOpacity(tester), 1);
      },
    );

    testWidgets(
      'a release past the limit that a PopScope refuses settles the item '
      'back and keeps the viewer',
      (tester) async {
        await pumpViewer(tester, canPop: false);
        final start = tester.getCenter(itemInView()).dy;

        final gesture = await dragBy(tester, -240);
        await tester.pump(_rest);
        await gesture.up();
        await tester.pumpAndSettle();

        expect(find.byType(MediaViewer), findsOneWidget);
        expect(dismissOf(tester).offset.value, 0);
        expect(tester.getCenter(itemInView()).dy, closeTo(start, 0.5));
        expect(groundOpacity(tester), 1);
      },
    );

    testWidgets("a fling against the drag's own way does not close", (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await dragBy(tester, 120);
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(
          const Offset(0, -10),
          timeStamp: Duration(seconds: 1, milliseconds: 8 * i),
        );
        await tester.pump(const Duration(milliseconds: 8));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(dismissOf(tester).offset.value, 0);
    });

    testWidgets('a zoomed item takes a vertical drag as a pan, not a close', (
      tester,
    ) async {
      await pumpViewer(tester);
      final viewer = tester.state<MediaViewerState>(find.byType(MediaViewer));
      viewer.zoom
        ..zoomIn()
        ..zoomIn();
      await tester.pumpAndSettle();

      final gesture = await dragBy(tester, -400);
      expect(dismissOf(tester).offset.value, 0);
      expect(groundOpacity(tester), 1);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
    });

    testWidgets(
      'under reduced motion the item still follows the finger and a short '
      'release jumps back',
      (tester) async {
        await pumpViewer(tester, reduceMotion: true);
        final start = tester.getCenter(itemInView()).dy;

        final gesture = await dragBy(tester, -100);
        expect(tester.getCenter(itemInView()).dy, lessThan(start - 40));
        await tester.pump(_rest);
        await gesture.up();
        await tester.pump();

        expect(tester.getCenter(itemInView()).dy, closeTo(start, 0.5));
        expect(groundOpacity(tester), 1);
      },
    );
  });
}
