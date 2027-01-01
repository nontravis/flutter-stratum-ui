import 'dart:async' show unawaited;

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kPrimaryButton, kSecondaryButton;
import 'package:flutter/rendering.dart'
    show RenderOpacity, RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'viewer_route.dart';

const Size _window = Size(400, 800);
const Duration _rest = Duration(milliseconds: 400);

void main() {
  late List<ReadyPicture> pictures;

  Future<void> pumpViewer(
    WidgetTester tester, {
    bool reduceMotion = false,
    bool canPop = true,
    bool isSettled = true,
    String? caption,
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
                for (final picture in pictures)
                  MediaViewerItem.image(picture, caption: caption),
              ];
              if (canPop) {
                unawaited(showMediaViewer(context, items: items));
              } else {
                Navigator.of(context).push(
                  viewerRoute(
                    (_) => PopScope(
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
    if (isSettled) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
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

    testWidgets('a drag keeps the controls in place and the picture at its '
        'size', (tester) async {
      await pumpViewer(tester);
      final controls = find
          .descendant(
            of: find.byType(MediaViewerDismiss),
            matching: find.byType(Opacity),
          )
          .first;
      final picture = find
          .descendant(of: itemInView(), matching: find.byType(RawImage))
          .first;
      final controlsTop = tester.getTopLeft(controls).dy;
      final size = tester.getSize(picture);
      final pictureTop = tester.getTopLeft(picture).dy;

      final gesture = await dragBy(tester, 100);

      expect(tester.getTopLeft(picture).dy, greaterThan(pictureTop + 50));
      expect(tester.getTopLeft(controls).dy, controlsTop);
      expect(tester.getSize(picture), size);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a drag in the frame after a short release is not pulled home '
        'by the settle', (tester) async {
      await pumpViewer(tester);
      final gesture = await dragBy(tester, 100);
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final dismiss = dismissOf(tester);
      expect(dismiss.offset.value, greaterThan(0));

      expect(dismiss.grab(), isTrue);
      dismiss.dragBy(40);
      final held = dismiss.offset.value;
      await tester.pump(const Duration(milliseconds: 100));

      expect(dismiss.offset.value, held);
      dismiss.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('an overscroll of a long caption pulls nothing', (
      tester,
    ) async {
      await pumpViewer(
        tester,
        caption: List.generate(
          80,
          (i) => 'Line $i of a long caption',
        ).join('\n'),
      );
      final caption = find.byType(MediaViewerCaption);

      final gesture = await tester.startGesture(tester.getCenter(caption));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(dismissOf(tester).offset.value, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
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

    testWidgets('a drag that starts while the viewer opens moves nothing', (
      tester,
    ) async {
      await pumpViewer(tester, isSettled: false);

      final gesture = await dragBy(tester, 240);
      expect(dismissOf(tester).offset.value, 0);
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

  group('drag with a mouse or a long first move', () {
    Future<TestGesture> dragFrom(
      WidgetTester tester,
      double dy, {
      PointerDeviceKind kind = PointerDeviceKind.mouse,
      int buttons = kPrimaryButton,
      double firstMove = 24,
    }) async {
      final gesture = await tester.startGesture(
        tester.getCenter(itemInView()),
        kind: kind,
        buttons: buttons,
      );
      await gesture.moveBy(Offset(0, firstMove));
      await tester.pump(const Duration(milliseconds: 50));
      final rest = (dy - firstMove) / 10;
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(Offset(0, rest));
        await tester.pump(const Duration(milliseconds: 50));
      }
      return gesture;
    }

    testWidgets('a mouse drag past a sixth of the height closes the viewer', (
      tester,
    ) async {
      await pumpViewer(tester);
      final start = tester.getCenter(itemInView()).dy;

      final gesture = await dragFrom(tester, 240);

      expect(tester.getCenter(itemInView()).dy, greaterThan(start + 150));
      expect(groundOpacity(tester), lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a short mouse drag settles the item back', (tester) async {
      await pumpViewer(tester);
      final start = tester.getCenter(itemInView()).dy;

      final gesture = await dragFrom(tester, 100);
      expect(tester.getCenter(itemInView()).dy, greaterThan(start + 40));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(dismissOf(tester).offset.value, 0);
      expect(tester.getCenter(itemInView()).dy, closeTo(start, 0.5));
      expect(groundOpacity(tester), 1);
    });

    testWidgets('a touch drag whose first move is long closes the viewer', (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await dragFrom(
        tester,
        240,
        kind: PointerDeviceKind.touch,
        firstMove: 40,
      );
      expect(dismissOf(tester).offset.value, greaterThan(150));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a stylus drag closes the viewer', (tester) async {
      await pumpViewer(tester);

      final gesture = await dragFrom(
        tester,
        240,
        kind: PointerDeviceKind.stylus,
      );
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a mouse fling closes the viewer after a short drag', (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(itemInView()),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 1; i <= 5; i++) {
        await gesture.moveBy(
          const Offset(0, 12),
          timeStamp: Duration(milliseconds: 8 * i),
        );
        await tester.pump(const Duration(milliseconds: 8));
      }
      await gesture.up(timeStamp: const Duration(milliseconds: 48));
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a zoomed item takes a vertical mouse drag as a pan', (
      tester,
    ) async {
      await pumpViewer(tester);
      final viewer = tester.state<MediaViewerState>(find.byType(MediaViewer));
      viewer.zoom
        ..zoomIn()
        ..zoomIn();
      await tester.pumpAndSettle();
      final before = viewer.zoom.transformation.value.getTranslation().y;

      final gesture = await dragFrom(tester, -240);
      expect(dismissOf(tester).offset.value, 0);
      expect(groundOpacity(tester), 1);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(
        viewer.zoom.transformation.value.getTranslation().y,
        lessThan(before),
      );
    });

    testWidgets('a vertical drag of the secondary button does nothing', (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await dragFrom(tester, 240, buttons: kSecondaryButton);
      expect(dismissOf(tester).offset.value, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(dismissOf(tester).offset.value, 0);
    });

    testWidgets('a mostly horizontal mouse drag never moves the item down', (
      tester,
    ) async {
      await pumpViewer(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(itemInView()),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(-20, 4));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(dismissOf(tester).offset.value, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
    });

    testWidgets('a handed-off drag moves the item by the whole travel of the '
        'finger', (tester) async {
      await pumpViewer(tester);

      final gesture = await tester.startGesture(tester.getCenter(itemInView()));
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 50));

      expect(dismissOf(tester).offset.value, closeTo(40, 0.01));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('after a pinch ends with one finger left the drag counts '
        'from that finger', (tester) async {
      await pumpViewer(tester);
      final viewer = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final center = tester.getCenter(itemInView());

      final first = await tester.startGesture(center, pointer: 1);
      await first.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 50));
      final second = await tester.startGesture(
        center + const Offset(150, 40),
        pointer: 2,
      );
      await second.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(viewer.zoom.scale, greaterThan(1));
      await second.moveBy(const Offset(-60, 0));
      await first.moveBy(const Offset(-100, 0));
      await second.moveBy(const Offset(-100, 0));
      await tester.pump();
      await second.up();
      await tester.pump();
      expect(viewer.zoom.isZoomed, isFalse);
      for (var i = 0; i < 10; i++) {
        await first.moveBy(const Offset(0, 24));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(dismissOf(tester).offset.value, greaterThan(133));
      await first.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a pointer cancelled in the middle of a drag settles the item '
        'back', (tester) async {
      await pumpViewer(tester);
      final start = tester.getCenter(itemInView()).dy;

      final gesture = await dragFrom(tester, 240);
      expect(dismissOf(tester).offset.value, greaterThan(150));
      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(dismissOf(tester).offset.value, 0);
      expect(tester.getCenter(itemInView()).dy, closeTo(start, 0.5));
    });

    for (final (name, change)
        in <(String, Future<void> Function(WidgetTester))>[
          (
            'a jump to another item',
            (tester) async => tester
                .state<MediaViewerState>(find.byType(MediaViewer))
                .showItem(1),
          ),
          (
            'an arrow key',
            (tester) => tester.sendKeyEvent(LogicalKeyboardKey.arrowRight),
          ),
        ]) {
      testWidgets('$name in the middle of a drag settles the item back '
          'over a full ground', (tester) async {
        await pumpViewer(tester);
        final gesture = await dragFrom(tester, 100);
        expect(dismissOf(tester).offset.value, greaterThan(40));

        await change(tester);
        await tester.pumpAndSettle();

        expect(dismissOf(tester).offset.value, 0);
        expect(groundOpacity(tester), 1);
        await gesture.up();
        await tester.pump(_rest);
        expect(find.byType(MediaViewer), findsOneWidget);
        expect(dismissOf(tester).offset.value, 0);
      });
    }

    testWidgets('a viewer closed in the middle of a drag raises no error', (
      tester,
    ) async {
      await pumpViewer(tester);
      await dragFrom(tester, 100);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(_rest);

      expect(tester.takeException(), isNull);
    });

    testWidgets('a second finger landing in the middle of a drag zooms and '
        'settles the item back', (tester) async {
      await pumpViewer(tester);
      final viewer = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final center = tester.getCenter(itemInView());

      final first = await tester.startGesture(center, pointer: 1);
      await first.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 50));
      await first.moveBy(const Offset(0, 120));
      await tester.pump(const Duration(milliseconds: 50));
      expect(dismissOf(tester).offset.value, greaterThan(133));
      final second = await tester.startGesture(
        center + const Offset(0, -200),
        pointer: 2,
      );
      await first.moveBy(const Offset(0, 40));
      await second.moveBy(const Offset(0, -80));
      await tester.pump();
      await first.up();
      await second.up();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(dismissOf(tester).offset.value, 0);
      expect(viewer.zoom.scale, greaterThan(1));
    });
  });
}
