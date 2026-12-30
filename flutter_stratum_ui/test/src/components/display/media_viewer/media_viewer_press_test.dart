import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'flick_rig.dart';
import 'load_reports.dart';
import 'media_viewer_clip_host.dart' show showSides;

const _macOS = TargetPlatformVariant({TargetPlatform.macOS});

/// The slips a tap allows, along each axis.
const _slips = [Offset(3, 0), Offset(0, 3), Offset(15, 0), Offset(0, 15)];

/// Previews a PDF as a button of the app's own, alone or in the viewer's scroll
/// of pages.
class _ButtonPreviewer extends MediaViewerPreviewer {
  const new(this.onPressed, {this.isPaged = false});

  final bool isPaged;

  static const button = ValueKey<String>('own button');

  /// Gets the place of the press on the button.
  final ValueChanged<Offset> onPressed;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) {
    final page = Center(
      child: GestureDetector(
        onTapUp: (details) => onPressed(details.localPosition),
        child: const ColoredBox(
          key: button,
          color: Color(0xFFFF0000),
          child: SizedBox(width: 120, height: 60),
        ),
      ),
    );
    if (!isPaged) return page;
    return request.pages(
      count: 1,
      aspectRatioOf: (_) => 0.7,
      pageBuilder: (_, _) => page,
    );
  }
}

/// Presses the mouse at [at] and lifts it [slip] further, in [moves] moves.
Future<void> _slip(
  WidgetTester tester,
  Offset at,
  Offset slip, {
  int moves = 20,
}) async {
  final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
  for (var i = 0; i < moves; i++) {
    await mouse.moveBy(slip / moves.toDouble());
    await tester.pump(const Duration(milliseconds: 16));
  }
  await mouse.up();
  await mouse.removePointer();
  await tester.pump(const Duration(milliseconds: 16));
}

Finder _named(String label) => find.byWidgetPredicate(
  (widget) => widget is StratumIconButton && widget.semanticLabel == label,
);

bool _isChromeShown(WidgetTester tester) => tester
    .widget<MediaViewerChromeFade>(find.byType(MediaViewerChromeFade))
    .visibility
    .isShown;

void main() {
  testWidgets('pointer and drag: a mouse click that slips on a control of the '
      'viewer presses it once and leaves the controls alone', (tester) async {
    var closes = 0;
    final runs = <String>[];
    final rig = await FlickRig.pump(
      tester,
      onClose: () => closes++,
      actions: [
        for (final name in ['Save', 'Copy', 'Print', 'Move'])
          MediaViewerAction(
            icon: PhosphorIconsRegular.star,
            label: name,
            onPressed: (_) => runs.add(name),
          ),
      ],
    );
    final strip = tester.getCenter(find.byType(MediaViewerStrip));

    /// What each press leaves, as the number it moves by one.
    final controls = <(String, Offset, int Function())>[
      ('Close', tester.getCenter(find.byType(StratumBackButton)), () => closes),
      ('an action', tester.getCenter(_named('Save')), () => runs.length),
      (
        'Zoom in',
        tester.getCenter(_named('Zoom in')),
        () => (rig.viewer.zoom.scale - 1) ~/ 0.5,
      ),
      ('Next', tester.getCenter(_named('Next')), () => rig.moved),
      ('the next thumbnail', strip + const Offset(50, 0), () => rig.moved),
      (
        'More',
        tester.getCenter(_named('More')),
        () => find.text('Print').evaluate().length,
      ),
    ];
    for (final (name, at, count) in controls) {
      for (final moves in [20, 1]) {
        for (final slip in _slips) {
          final before = count();
          if (name == 'Next') await showSides(tester, _named('Next'));
          await _slip(tester, at, slip, moves: moves);
          await rig.rest(const Duration(milliseconds: 800));

          final reason = '$name, $slip in $moves';
          expect(count(), before + 1, reason: reason);
          expect(_isChromeShown(tester), isTrue, reason: reason);
          if (name == 'More') {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          }
          rig.viewer.zoom.reset(animate: false);
          await rig.goHome();
        }
      }
    }
  }, variant: _macOS);

  testWidgets('in an app drawn at half its size a mouse click that slips on a '
      'control still presses it', (tester) async {
    final rig = await FlickRig.pump(
      tester,
      wrap: (app) => Transform.scale(scale: 0.5, child: app),
    );

    for (final slip in _slips) {
      await showSides(tester, _named('Next'));
      await _slip(tester, tester.getCenter(_named('Next')), slip);
      await rig.rest(const Duration(milliseconds: 800));
      expect(rig.moved, 1, reason: '$slip');
      await rig.goHome();
    }
  }, variant: _macOS);

  testFailedLoads(
    'pointer and drag: a mouse click that slips on a button of a page presses '
    'it once, where the pointer is, and leaves the controls alone',
    (tester) async {
      Future<void> expectPresses(Finder button, ValueGetter<int> count) async {
        // Off the center, where a screen reader's tap would land.
        final box = tester.getRect(button.hitTestable().first);
        final at = Offset(box.left + box.width * 0.25, box.center.dy);
        // One move is a quick hand's, which the deepest gesture claims first.
        for (final moves in [20, 1]) {
          for (final slip in _slips) {
            final before = count();
            await _slip(tester, at, slip, moves: moves);
            for (var i = 0; i < 20; i++) {
              await tester.pump(const Duration(milliseconds: 50));
            }
            final reason = '$button, $slip in $moves';
            expect(count(), before + 1, reason: reason);
            expect(_isChromeShown(tester), isTrue, reason: reason);
          }
        }
      }

      await FlickRig.pump(tester, page: FlickPage.failed);
      await expectPresses(find.text('Retry'), () => FlickRig.failedLoads);

      for (final isPaged in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        final presses = <Offset>[];
        await FlickRig.pump(
          tester,
          page: FlickPage.pdf,
          previewers: [_ButtonPreviewer(presses.add, isPaged: isPaged)],
        );
        await expectPresses(
          find.byKey(_ButtonPreviewer.button),
          () => presses.length,
        );
        expect(presses.map((place) => place.dx), everyElement(lessThan(50)));
      }
    },
  );

  testFailedLoads(
    'a mouse press on a button of a page that is cancelled after a slip '
    'presses nothing and leaves the controls alone',
    (tester) async {
      await FlickRig.pump(tester, page: FlickPage.failed);
      for (final slip in _slips) {
        final before = FlickRig.failedLoads;
        final mouse = await tester.startGesture(
          tester.getCenter(find.text('Retry').hitTestable().first),
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveBy(slip);
        await tester.pump(const Duration(milliseconds: 50));
        await mouse.cancel();
        await mouse.removePointer();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(FlickRig.failedLoads, before, reason: '$slip');
        expect(_isChromeShown(tester), isTrue, reason: '$slip');
      }
    },
  );

  testFailedLoads(
    'a mouse drag that starts on a control pages, scrubs, or closes, and '
    'presses nothing',
    (tester) async {
      var closes = 0;
      final rig = await FlickRig.pump(
        tester,
        page: FlickPage.failed,
        onClose: () => closes++,
      );
      final loads = FlickRig.failedLoads;
      final retry = tester.getCenter(find.text('Retry').hitTestable().first);
      final next = tester.getCenter(_named('Next'));
      for (final at in [next, retry]) {
        if (at == next) await showSides(tester, _named('Next'));
        await _slip(tester, at, const Offset(500, 0));
        await rig.rest(const Duration(milliseconds: 800));
        expect(rig.moved, -1, reason: '$at');
        await rig.goHome();
        await rig.rest(const Duration(seconds: 1));

        final before = closes;
        if (at == next) await showSides(tester, _named('Next'));
        await _slip(tester, at, const Offset(0, 300));
        await rig.rest(const Duration(milliseconds: 800));
        expect(closes, before + 1, reason: '$at');
        expect(rig.moved, 0, reason: '$at');
      }
      // The pages passed load; the one in view never tries again.
      final here = FlickRig.failedLoads;
      expect(here, greaterThanOrEqualTo(loads));

      final strip = tester.getCenter(find.byType(MediaViewerStrip));
      await _slip(tester, strip + const Offset(50, 0), const Offset(-100, 0));
      await rig.rest(const Duration(seconds: 2));
      expect(rig.moved, greaterThan(0));
    },
  );

  testWidgets('a mouse drag that starts on a button of a zoomed page pans the '
      'page', (tester) async {
    final presses = <Offset>[];
    final rig = await FlickRig.pump(
      tester,
      page: FlickPage.pdf,
      previewers: [_ButtonPreviewer(presses.add, isPaged: true)],
    );
    final button = find.byKey(_ButtonPreviewer.button).hitTestable().first;
    rig.viewer.zoom.zoomBy(2, tester.getCenter(button));
    await rig.rest(const Duration(milliseconds: 600));
    final before = tester.getCenter(button);

    await _slip(tester, before, const Offset(100, 0));
    await rig.rest(const Duration(milliseconds: 600));

    expect(tester.getCenter(button).dx - before.dx, greaterThan(75));
    expect(presses, isEmpty);
    expect(rig.moved, 0);
  }, variant: _macOS);

  testWidgets('a mouse click that slips on a picture or on the pages of a file '
      'toggles the controls', (tester) async {
    for (final page in [FlickPage.picture, FlickPage.pdf]) {
      await tester.pumpWidget(const SizedBox());
      final rig = await FlickRig.pump(tester, page: page);
      var isShown = true;
      for (final moves in [20, 1]) {
        for (final slip in _slips) {
          await _slip(tester, rig.center, slip, moves: moves);
          await rig.rest(const Duration(milliseconds: 500));
          final reason = '${page.name}, $slip in $moves';
          expect(_isChromeShown(tester), isShown = !isShown, reason: reason);
          expect(rig.moved, 0, reason: reason);
        }
      }
    }
  }, variant: _macOS);

  testWidgets('a mouse press that stops a fling of the pages of a file leaves '
      'the controls alone', (tester) async {
    for (final slip in [Offset.zero, ..._slips]) {
      await tester.pumpWidget(const SizedBox());
      final rig = await FlickRig.pump(tester, page: FlickPage.pdf);
      final pan = await tester.createGesture(kind: PointerDeviceKind.trackpad);
      await pan.panZoomStart(rig.center);
      for (var i = 1; i <= 6; i++) {
        await pan.panZoomUpdate(
          rig.center,
          pan: Offset(0, -40.0 * i),
          timeStamp: Duration(milliseconds: 10 * i),
        );
        await tester.pump(const Duration(milliseconds: 10));
      }
      await pan.panZoomEnd(timeStamp: const Duration(milliseconds: 65));
      await tester.pump(const Duration(milliseconds: 50));
      final flinging = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .where((list) => list.position.isScrollingNotifier.value);
      expect(flinging, isNotEmpty);

      await _slip(tester, rig.center, slip);
      await rig.rest(const Duration(seconds: 1));

      expect(_isChromeShown(tester), isTrue, reason: '$slip');
    }
  }, variant: _macOS);

  testWidgets('a mouse that pans a zoomed item a few px leaves the controls '
      'alone', (tester) async {
    final rig = await FlickRig.pump(tester);
    rig.viewer.zoom.zoomIn();
    await rig.rest(const Duration(milliseconds: 500));

    await _slip(tester, rig.center, const Offset(12, 0));
    await rig.rest(const Duration(milliseconds: 500));

    expect(_isChromeShown(tester), isTrue);
  }, variant: _macOS);

  testWidgets('pointer and drag: inside a zoom of the whole app a mouse drag '
      'from the page or from the bar pages and closes', (tester) async {
    var closes = 0;
    final rig = await FlickRig.pump(
      tester,
      page: FlickPage.card,
      onClose: () => closes++,
      wrap: (app) => InteractiveViewer(minScale: 1, child: app),
    );

    for (final (index, at) in [
      rig.center,
      tester.getCenter(find.byType(MediaViewerCounter)),
    ].indexed) {
      await _slip(tester, at, const Offset(-600, 0));
      await rig.rest(const Duration(milliseconds: 800));
      expect(rig.moved, 1, reason: '$at');
      await rig.goHome();

      await _slip(tester, at, const Offset(0, 300));
      await rig.rest(const Duration(milliseconds: 800));
      expect(closes, index + 1, reason: '$at');
    }
  }, variant: _macOS);
}
