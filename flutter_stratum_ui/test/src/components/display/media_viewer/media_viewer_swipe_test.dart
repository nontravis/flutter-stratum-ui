import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'flick_rig.dart';
import 'load_reports.dart';
import 'recorded_flick_streams.dart';

const _macOS = TargetPlatformVariant({TargetPlatform.macOS});
const Size _phone = Size(400, 800);

/// Previews a PDF as a slider alone, as a player shows its place in a clip.
class _SliderPreviewer extends MediaViewerPreviewer {
  const new(this.value);

  final ValueNotifier<double> value;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      Center(child: SizedBox(height: 60, child: _slider(value)));
}

/// Previews a PDF as a button of the app's own, alone or in the viewer's scroll
/// of pages.
class _ButtonPreviewer extends MediaViewerPreviewer {
  const new(this.onPressed, {this.isPaged = false});

  final bool isPaged;

  static const button = ValueKey<String>('own button');

  final VoidCallback onPressed;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) {
    final page = Center(
      child: GestureDetector(
        onTap: onPressed,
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

Widget _slider(ValueNotifier<double> value) => Material(
  child: ValueListenableBuilder(
    valueListenable: value,
    builder: (context, shown, _) =>
        Slider(value: shown, onChanged: (next) => value.value = next),
  ),
);

/// Moves a finger or the mouse from the middle of the slider to the right, and
/// down by as much as closes the viewer.
Future<void> _dragSlider(WidgetTester tester, PointerDeviceKind kind) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(Slider).hitTestable().first),
    kind: kind,
  );
  await gesture.moveBy(const Offset(40, 0));
  await tester.pump(const Duration(milliseconds: 16));
  for (var i = 0; i < 6; i++) {
    await gesture.moveBy(const Offset(20, 30));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  /// The text of the counter.
  String counterOf(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byType(MediaViewerCounter),
          matching: find.byType(Text),
        ),
      )
      .data!;

  bool isChromeShown(WidgetTester tester) => tester
      .widget<MediaViewerChromeFade>(find.byType(MediaViewerChromeFade))
      .visibility
      .isShown;

  /// The number on the counter, counted from the item a run starts on.
  int counted(WidgetTester tester) =>
      int.parse(counterOf(tester).split(' ').first) - 1 - FlickRig.home;

  group('recorded flicks', () {
    for (final (name, stream, moved) in const [
      ('16 fast flicks', recordedFastFlicksInChrome, 16),
      ('5 flicks at a normal pace', recordedNormalFlicksInChrome, 5),
      ('8 light flicks', recordedLightFlicksInChrome, 8),
      ('3 flicks on and 3 back', recordedBackAndForthFlicksInChrome, 0),
      ('one hard flick', recordedHardFlickInChrome, 1),
    ]) {
      testWidgets('$name move as many items where the browser tells of '
          'momentum, and at most one more or less where it does not', (
        tester,
      ) async {
        final rig = await FlickRig.pump(tester);

        await rig.play(rig.recorded(stream, isFlagged: true));
        expect(rig.moved, moved);

        await rig.goHome();
        await rig.play(rig.recorded(stream));
        expect(rig.moved, closeTo(moved, 1));
      });
    }

    for (final (name, stream, moved) in const [
      ('fast', recordedFastFlicksInChrome, 16),
      ('normal', recordedNormalFlicksInChrome, 5),
      ('light', recordedLightFlicksInChrome, 8),
      ('back and forth', recordedBackAndForthFlicksInChrome, 0),
    ]) {
      testWidgets('the fingers of the $name recording, as native pans, move '
          'one item each', (tester) async {
        final rig = await FlickRig.pump(tester);

        await rig.play(rig.recordedPans(stream));

        expect(rig.moved, moved);
      }, variant: _macOS);
    }

    testWidgets('one hard flick in Safari, whose events come in uneven pairs, '
        'moves one item', (tester) async {
      final rig = await FlickRig.pump(tester);

      await rig.play(rig.recorded(recordedHardFlickInSafari));

      expect(rig.moved, 1);
    });

    testWidgets('a trackpad the browser reports as a mouse pages as a trackpad '
        'once the viewer is told', (tester) async {
      final rig = await FlickRig.pump(tester);

      await rig.play(
        rig.recorded(
          recordedNormalFlicksInChrome,
          kind: PointerDeviceKind.mouse,
          isTrackpad: true,
        ),
      );

      expect(rig.moved, 5);
    });
  });

  group('runs of quick flicks', () {
    final paths = <(String, Size, TargetPlatform, _Run)>[
      (
        'a web trackpad with the momentum flag',
        const Size(1280, 800),
        TargetPlatform.macOS,
        (rig, count, {required alternates}) =>
            rig.webFlicks(count, gapMs: 80, alternates: alternates),
      ),
      (
        'a web trackpad with no flag',
        const Size(1280, 800),
        TargetPlatform.macOS,
        (rig, count, {required alternates}) => rig.webFlicks(
          count,
          gapMs: 80,
          alternates: alternates,
          flag: MomentumFlag.missing,
        ),
      ),
      (
        'a web trackpad on a system with no momentum',
        const Size(1280, 800),
        TargetPlatform.linux,
        (rig, count, {required alternates}) => rig.webFlicks(
          count,
          gapMs: 80,
          alternates: alternates,
          flag: MomentumFlag.neverSet,
          hasMomentum: false,
        ),
      ),
      (
        'native pans',
        const Size(1280, 800),
        TargetPlatform.macOS,
        (rig, count, {required alternates}) => FlickRig.inARow(
          count,
          smallFlick,
          (moves, at) => rig.pan(moves, at: at),
          gapMs: 80,
          alternates: alternates,
        ),
      ),
      (
        'touch',
        _phone,
        TargetPlatform.android,
        (rig, count, {required alternates}) => FlickRig.inARow(
          count,
          smallFlick,
          (moves, at) => rig.drag(moves, at: at),
          gapMs: 80,
          alternates: alternates,
        ),
      ),
      (
        'a mouse drag',
        const Size(1280, 800),
        TargetPlatform.windows,
        (rig, count, {required alternates}) => FlickRig.inARow(
          count,
          smallFlick,
          (moves, at) => rig.drag(moves, at: at, kind: PointerDeviceKind.mouse),
          gapMs: 80,
          alternates: alternates,
        ),
      ),
    ];
    for (final (name, window, platform, run) in paths) {
      testWidgets('5 and 10 flicks of $name, 80 ms apart, move one item each, '
          'the same way and back and forth', (tester) async {
        final rig = await FlickRig.pump(tester, window: window);
        for (final count in [5, 10]) {
          await rig.play(run(rig, count, alternates: false));
          expect(rig.moved, count, reason: '$count the same way');
          await rig.goHome();

          final aims = <int>[FlickRig.home];
          await rig.play(
            run(rig, count, alternates: true),
            onFrame: () {
              final aim = rig.pager.aimedPage;
              if (aim != aims.last) aims.add(aim);
            },
          );
          expect(aims, hasLength(count + 1), reason: '$count back and forth');
          expect(rig.moved, count.isOdd ? 1 : 0);
          await rig.goHome();
        }
      }, variant: TargetPlatformVariant.only(platform));
    }

    testWidgets('quick flicks move one item each on every kind of page', (
      tester,
    ) async {
      final rig = await FlickRig.pump(tester, page: FlickPage.mixed);

      await rig.play(rig.webFlicks(10, gapMs: 80));
      expect(rig.moved, 10);
      await rig.goHome();

      await rig.play(
        FlickRig.inARow(
          10,
          largeFlick,
          (moves, at) => rig.pan(moves, at: at),
          gapMs: 80,
        ),
      );
      expect(rig.moved, 10);
    }, variant: _macOS);

    testWidgets('under right-to-left text quick flicks to the right move on', (
      tester,
    ) async {
      final rig = await FlickRig.pump(tester, direction: TextDirection.rtl);

      await rig.play(
        FlickRig.inARow(5, smallFlick, (moves, at) {
          return rig.pan([for (final move in moves) -move], at: at);
        }, gapMs: 80),
      );

      expect(rig.moved, 5);
    }, variant: _macOS);

    testWidgets('reduced motion: quick flicks move one item each, and each '
        'item stands at once', (tester) async {
      final rig = await FlickRig.pump(tester, reducesMotion: true);
      final stood = <double>{};

      await rig.play(
        rig.webFlicks(5, gapMs: 80),
        onFrame: () {
          if (!rig.pager.isDragging) stood.add(rig.pager.page!);
        },
      );

      expect(rig.moved, 5);
      expect(
        stood,
        everyElement(isIn(const [20.0, 21.0, 22.0, 23.0, 24.0, 25.0])),
      );
    });
  });

  group('each flick is heard', () {
    testWidgets('where the browser tells of momentum, the next item is aimed '
        'at as the fingers lift', (tester) async {
      final rig = await FlickRig.pump(tester);
      final events = rig.webFlicks(1, gapMs: 0);
      const lift = 7 * flickFrame;

      int? aimed;
      var now = 0;
      await rig.play(
        events,
        onFrame: () {
          now += flickFrame;
          if (rig.pager.aimedPage != FlickRig.home) aimed ??= now;
        },
      );

      expect(aimed, inInclusiveRange(lift, lift + 2 * flickFrame));
    });

    testWidgets('a late frame that carries three moves of momentum moves no '
        'second item', (tester) async {
      final rig = await FlickRig.pump(tester);
      const late = 24;

      await rig.play([
        for (var i = 0; i < late; i++)
          rig.wheel(i * flickFrame, Offset(recordedFlickShape[i], 0)),
        rig.wheel(
          (late + 2) * flickFrame,
          Offset(
            recordedFlickShape[late] +
                recordedFlickShape[late + 1] +
                recordedFlickShape[late + 2],
            0,
          ),
        ),
        for (var i = late + 3; i < recordedFlickShape.length; i++)
          rig.wheel(i * flickFrame, Offset(recordedFlickShape[i], 0)),
      ]);

      expect(rig.moved, 1);
    });

    testWidgets('a flick that speeds up smoothly inside the momentum of the '
        'one before moves a second item', (tester) async {
      final rig = await FlickRig.pump(tester);
      const kept = 32;
      const next = <double>[1, 2, 3, 5, 8, 12, 15, 12, 10];

      await rig.play([
        for (var i = 0; i < kept; i++)
          rig.wheel(i * flickFrame, Offset(recordedFlickShape[i], 0)),
        for (final (i, dx) in next.indexed)
          rig.wheel((kept + 1 + i) * flickFrame, Offset(dx, 0)),
      ]);

      expect(rig.moved, 2);
    });

    for (final page in [FlickPage.picture, FlickPage.text]) {
      testWidgets('flicks whose first event leans up or down page on a '
          '${page.name}', (tester) async {
        final rig = await FlickRig.pump(tester, page: page);

        for (final first in const [Offset(1, 2), Offset(1, -1)]) {
          await rig.play(rig.webFlicks(5, gapMs: 160, first: first));
          expect(rig.moved, 5, reason: 'first event $first');
          await rig.goHome();
        }
      });
    }

    testWidgets('a pan with a late frame before its last small move pages the '
        'way it travelled', (tester) async {
      final rig = await FlickRig.pump(tester);

      // Its curve through uneven frames reads as moving back.
      await rig.play(
        rig.panAt(
          const [
            FlickMove(0, -2),
            FlickMove(4000, 0),
            FlickMove(135000, -6),
            FlickMove(149000, -56),
            FlickMove(174000, -38),
            FlickMove(183000, -3),
          ],
          start: -1000,
          end: 184000,
        ),
      );

      expect(rig.moved, 1);
    }, variant: _macOS);

    for (final page in [
      FlickPage.picture,
      FlickPage.card,
      FlickPage.text,
      FlickPage.loading,
    ]) {
      testWidgets('a native pan whose second event jumps pages on a '
          '${page.name}', (tester) async {
        final rig = await FlickRig.pump(tester, page: page);

        await rig.play(rig.pan(const [-3, -41, -67, -60, -60, -60]));

        expect(rig.moved, 1);
      }, variant: _macOS);
    }

    for (final (name, start) in <(String, _Start)>[
      ('an arrow key', (rig) => rig.key(0, LogicalKeyboardKey.arrowRight)),
      (
        'a notch of the mouse wheel',
        (rig) =>
            rig.wheel(0, const Offset(0, 100), kind: PointerDeviceKind.mouse),
      ),
    ]) {
      testWidgets('a flick while $name moves the page is heard', (
        tester,
      ) async {
        final rig = await FlickRig.pump(tester);
        const at = 80000;
        final left = [for (final move in largeFlick) -move];

        for (final flick in [
          rig.pan(left, at: at),
          rig.drag(left, at: at),
          rig.drag(left, at: at, kind: PointerDeviceKind.mouse),
        ]) {
          await rig.play([start(rig), ...flick]);
          expect(rig.moved, 2);
          await rig.goHome();
        }
      }, variant: _macOS);
    }

    testWidgets('a flick that starts on the page that leaves pages, though '
        'that page goes before the finger lifts', (tester) async {
      final rig = await FlickRig.pump(tester);
      final leaving = find.byWidgetPredicate(
        (widget) =>
            widget is MediaViewerPage && widget.position == FlickRig.home + 1,
      );
      var isGone = false;

      await rig.play(
        [
          ...rig.drag([for (final move in largeFlick) -move]),
          ...rig.drag(
            const [-60, -70, -70, -60, -60, -50],
            at: 187000,
            from: () {
              final edge = tester.getTopRight(leaving);
              expect(edge.dx, greaterThan(40));
              return edge + const Offset(-20, 400);
            },
          ),
          FlickEvent(289000, (_) async => isGone = leaving.evaluate().isEmpty),
        ]..sort((a, b) => a.at.compareTo(b.at)),
      );

      expect(isGone, isTrue);
      expect(rig.moved, 2);
    });

    testWidgets('a press on the gap between two pages that move drags on', (
      tester,
    ) async {
      final rig = await FlickRig.pump(tester);
      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        await rig.play([
          rig.key(0, LogicalKeyboardKey.arrowRight),
          ...rig.drag(
            [for (final move in largeFlick) -move],
            at: 100000,
            kind: kind,
            from: () {
              final page = rig.pager.page!;
              return Offset((page.ceil() - page) * rig.window.width, 400);
            },
          ),
        ]);
        expect(rig.moved, 2, reason: kind.name);
        await rig.goHome();
      }
    });

    testWidgets('pointer and drag: a swipe that starts on a side button, the '
        'top bar, or the counter pages, and a tap there still presses', (
      tester,
    ) async {
      final rig = await FlickRig.pump(tester);
      final next = tester.getCenter(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Next',
        ),
      );
      final left = [for (final move in largeFlick) -move];
      for (final over in [
        next,
        tester.getCenter(find.byType(MediaViewerTopBar)),
        tester.getCenter(find.byType(MediaViewerCounter)),
      ]) {
        for (final flick in [
          rig.drag(left, from: () => over),
          rig.drag(left, from: () => over, kind: PointerDeviceKind.mouse),
          rig.pan(left, over: over),
          [rig.wheel(0, const Offset(60, 0), over: over)],
        ]) {
          await rig.play(flick);
          expect(rig.moved, 1, reason: 'over $over');
          await rig.goHome();
        }
      }
    }, variant: _macOS);

    testWidgets('pointer and drag: a click or a tap that slips still presses '
        'a side button, and still hides the controls from a page', (
      tester,
    ) async {
      final rig = await FlickRig.pump(tester);
      final next = tester.getCenter(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Next',
        ),
      );
      Future<void> press(
        Offset at,
        PointerDeviceKind kind, {
        Offset slip = const Offset(4, 0),
      }) async {
        final gesture = await tester.startGesture(at, kind: kind);
        for (var i = 0; i < 4; i++) {
          await gesture.moveBy(slip);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await rig.rest(const Duration(milliseconds: 500));
      }

      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        for (final slip in const [Offset(4, 0), Offset(0, 4)]) {
          await press(next, kind, slip: slip);
          expect(rig.moved, 1, reason: '${kind.name} $slip');
          await rig.goHome();
        }

        await press(rig.center, kind);
        expect(rig.moved, 0, reason: kind.name);
        expect(isChromeShown(tester), isFalse, reason: kind.name);
        await press(rig.center, kind);
        expect(isChromeShown(tester), isTrue, reason: kind.name);
      }
    }, variant: _macOS);

    testFailedLoads(
      'pointer and drag: a click that slips on a button of a page '
      'presses it and leaves the controls alone',
      (tester) async {
        Future<void> expectPresses(
          Finder button,
          ValueGetter<int> count,
        ) async {
          final at = tester.getCenter(button.hitTestable().first);
          // One move is a quick hand's, which the deepest gesture claims first.
          for (final moves in [20, 1]) {
            for (final slip in const [
              Offset(3, 0),
              Offset(0, 3),
              Offset(16, 0),
            ]) {
              final before = count();
              await _slip(tester, at, slip, moves: moves);
              for (var i = 0; i < 20; i++) {
                await tester.pump(const Duration(milliseconds: 50));
              }
              final reason = '$button, $slip in $moves';
              expect(count(), before + 1, reason: reason);
              expect(isChromeShown(tester), isTrue, reason: reason);
            }
          }
        }

        await FlickRig.pump(tester, page: FlickPage.failed);
        await expectPresses(find.text('Retry'), () => FlickRig.failedLoads);

        for (final isPaged in [false, true]) {
          await tester.pumpWidget(const SizedBox());
          var presses = 0;
          await FlickRig.pump(
            tester,
            page: FlickPage.pdf,
            previewers: [_ButtonPreviewer(() => presses++, isPaged: isPaged)],
          );
          await expectPresses(
            find.byKey(_ButtonPreviewer.button),
            () => presses,
          );
        }
      },
    );

    testWidgets('a click that slips on the pages of a file toggles the '
        'controls', (tester) async {
      final rig = await FlickRig.pump(tester, page: FlickPage.pdf);
      for (final (index, slip) in const [
        Offset(3, 0),
        Offset(0, 3),
        Offset(16, 0),
        Offset(0, 16),
      ].indexed) {
        await _slip(tester, rig.center, slip, moves: 1);
        await rig.rest(const Duration(milliseconds: 500));
        expect(isChromeShown(tester), index.isOdd, reason: '$slip');
        expect(rig.moved, 0);
      }
    }, variant: _macOS);

    testWidgets('pointer and drag: a click that slips on a thumbnail shows its '
        'item', (tester) async {
      final rig = await FlickRig.pump(tester);
      final here = tester.getCenter(find.byType(MediaViewerStrip));

      await _slip(tester, here + const Offset(120, 0), const Offset(4, 0));
      await rig.rest(const Duration(seconds: 1));
      final straight = rig.moved;
      await rig.goHome();
      await tester.tapAt(
        here + const Offset(120, 0),
        kind: PointerDeviceKind.mouse,
      );
      await rig.rest(const Duration(seconds: 1));

      expect(rig.moved, greaterThan(0));
      expect(straight, rig.moved);
    }, variant: _macOS);

    testWidgets('pointer and drag: inside a zoom of the whole app a mouse '
        'swipes from a side button, and a click on it that slips presses '
        'it', (tester) async {
      final rig = await FlickRig.pump(
        tester,
        page: FlickPage.card,
        wrap: (app) => InteractiveViewer(minScale: 1, child: app),
      );
      final next = tester.getCenter(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Next',
        ),
      );

      for (final slip in const [
        Offset(4, 0),
        Offset(0, 4),
        // A swipe on to the next item, too.
        Offset(-600, 0),
      ]) {
        await _slip(tester, next, slip);
        await rig.rest(const Duration(milliseconds: 800));
        expect(rig.moved, 1, reason: '$slip');
        await rig.goHome();
      }
    }, variant: _macOS);

    testWidgets('a mouse that pans a zoomed item a few px leaves the controls '
        'alone', (tester) async {
      final rig = await FlickRig.pump(tester);
      rig.viewer.zoom.zoomIn();
      await rig.rest(const Duration(milliseconds: 500));

      await _slip(tester, rig.center, const Offset(12, 0));
      await rig.rest(const Duration(milliseconds: 500));

      expect(isChromeShown(tester), isTrue);
    }, variant: _macOS);

    testWidgets('one notch of a mouse wheel in a native app moves one item, '
        'however slowly it turned', (tester) async {
      final rig = await FlickRig.pump(tester);
      for (final notch in [4.0, 12.0, 40.0]) {
        await rig.play([rig.nativeWheel(0, Offset(0, notch))]);
        expect(rig.moved, 1, reason: '$notch px');
        await rig.goHome();
      }
    }, variant: _macOS);

    testWidgets('a light flick whose trackpad shows only as momentum begins '
        'moves one item', (tester) async {
      final rig = await FlickRig.pump(tester);

      await rig.play([
        for (final (i, dx) in const [4.0, 8.0, 9.0, 8.0, 6.0, 5.0].indexed)
          rig.wheel(
            i * flickFrame,
            Offset(dx, 0),
            kind: PointerDeviceKind.mouse,
            isTrackpad: i >= 4,
            isMomentum: i >= 4,
          ),
      ]);

      expect(rig.moved, 1);
    });

    for (final page in [FlickPage.picture, FlickPage.text]) {
      testWidgets('a second finger that touches briefly leaves the swipe of '
          'the first on a ${page.name}, which moves one item', (tester) async {
        final rig = await FlickRig.pump(tester, page: page, window: _phone);
        for (final before in [60.0, 200.0]) {
          final first = await tester.startGesture(
            const Offset(380, 550),
            pointer: 1,
          );
          await first.moveBy(const Offset(-45, 0));
          await tester.pump(const Duration(milliseconds: 100));
          await first.moveBy(Offset(45 - before, 0));
          await tester.pump(const Duration(milliseconds: 100));

          final second = await tester.startGesture(
            const Offset(100, 650),
            pointer: 2,
          );
          await tester.pump(const Duration(milliseconds: 50));
          await second.up();
          await rig.rest(const Duration(milliseconds: 400));
          for (var i = 0; i < 9; i++) {
            await first.moveBy(const Offset(-18, 0));
            await tester.pump(const Duration(milliseconds: 16));
          }
          await first.up();
          await rig.rest(const Duration(milliseconds: 800));

          expect(rig.moved, 1, reason: 'after $before px');
          await rig.goHome();
        }
      });
    }

    testWidgets('quick flicks that drift down move one item each on texts and '
        'scroll none', (tester) async {
      final rig = await FlickRig.pump(tester, page: FlickPage.text);
      var scrolled = 0.0;

      await rig.play(
        rig.recorded(
          recordedFastFlicksInChrome,
          isFlagged: true,
          mirrorsDrift: true,
        ),
        onFrame: () {
          for (final list in tester.stateList<ScrollableState>(
            find.descendant(
              of: find.byType(MediaViewerPage),
              matching: find.byType(Scrollable),
            ),
          )) {
            scrolled = math.max(scrolled, list.position.pixels);
          }
        },
      );

      expect(rig.moved, 16);
      expect(scrolled, lessThan(10));
    });

    testWidgets('a flick over a long caption that drifts down pages, and never '
        'scrolls the caption', (tester) async {
      final rig = await FlickRig.pump(
        tester,
        caption: List.filled(60, 'A long line of the caption.').join('\n'),
      );
      final caption = find.byType(MediaViewerCaption);
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: caption, matching: find.byType(Scrollable)),
      );

      await rig.play([
        for (var i = 0; i < 9; i++)
          rig.wheel(
            i * flickFrame,
            i < 7 ? const Offset(5, 2) : const Offset(4, 1),
            isMomentum: i >= 7,
            over: tester.getCenter(caption),
          ),
      ]);

      expect(rig.moved, 1);
      expect(scroll.position.pixels, 0);
    });

    testWidgets('a trackpad the browser shows only some events into a flick '
        'moves one item', (tester) async {
      final rig = await FlickRig.pump(tester);

      await rig.play([
        for (var i = 0; i < 30; i++)
          rig.wheel(
            i * flickFrame,
            const Offset(20, 0),
            kind: PointerDeviceKind.mouse,
            isTrackpad: i >= 5,
            isMomentum: i >= 8,
          ),
      ]);

      expect(rig.moved, 1);
    });

    testWidgets('one notch of a mouse wheel moves one item, however few px the '
        'system or the screen makes of it', (tester) async {
      final rig = await FlickRig.pump(tester);
      for (final (delta, scale) in [
        // An accelerated wheel turned slowly, and one on a screen of ratio 3.
        (const Offset(0, 4), 1.0),
        (const Offset(0, 19), 3.0),
      ]) {
        await rig.play([
          rig.wheel(
            0,
            delta,
            kind: PointerDeviceKind.mouse,
            travelScale: scale,
            notches: const Offset(0, 1),
          ),
        ]);
        expect(rig.moved, 1, reason: '$delta');
        await rig.goHome();
      }
    });

    testWidgets('on a screen where Flutter tells a third of the travel, the '
        'page follows the whole of it', (tester) async {
      final rig = await FlickRig.pump(tester);
      var farthest = 0.0;

      await rig.play(
        [
          for (var i = 0; i < 10; i++)
            rig.wheel(
              i * flickFrame,
              const Offset(10, 0),
              travelScale: 3,
              isMomentum: false,
            ),
        ],
        onFrame: () {
          if (rig.pager.isDragging) {
            farthest = math.max(farthest, rig.pager.page! - FlickRig.home);
          }
        },
      );

      expect(farthest * rig.window.width, closeTo(300, 1));
      expect(rig.moved, 1);
    });

    testWidgets('screen reader: Zoom in, pressed while the controls name the '
        'next item, zooms that item', (tester) async {
      final rig = await FlickRig.pump(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 50));
      expect(rig.moved, 0);
      expect(counted(tester), 1);
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Zoom in',
        ),
      );
      await rig.rest(const Duration(milliseconds: 600));

      expect(rig.moved, 1);
      expect(rig.viewer.zoom.scale, 1.5);
    });

    testWidgets('the counter and the strip follow each flick of a run at once, '
        'and the item in view changes as the pager rests', (tester) async {
      final rig = await FlickRig.pump(tester);
      const gap = 80;
      final flicks = FlickRig.inARow(
        5,
        smallFlick,
        (moves, at) => rig.pan(moves, at: at),
        gapMs: gap,
      );
      final lifts = [
        for (var i = 0; i < flicks.length; i++)
          if (i == flicks.length - 1 || flicks[i + 1].at - flicks[i].at > 50000)
            flicks[i].at,
      ];

      final shown = <int>[];
      final marked = <int>[];
      final rested = <int>{};
      await rig.play(
        [
          ...flicks,
          for (final lift in lifts)
            FlickEvent(lift + 2 * flickFrame, (_) async {
              shown.add(counted(tester));
              marked.add(
                tester
                        .widget<MediaViewerStrip>(find.byType(MediaViewerStrip))
                        .index
                        .value -
                    FlickRig.home,
              );
              rested.add(rig.moved);
            }),
        ]..sort((a, b) => a.at.compareTo(b.at)),
      );

      expect(shown, [1, 2, 3, 4, 5]);
      expect(marked, shown);
      expect(rested, isNot(contains(5)));
      expect(rig.moved, 5);
    }, variant: _macOS);
  });

  group('what a swipe leaves alone', () {
    testWidgets('a light pan that momentum would not follow settles back', (
      tester,
    ) async {
      final rig = await FlickRig.pump(tester);

      await rig.play(rig.pan(List.filled(8, -1.5)));

      expect(rig.moved, 0);
      expect(rig.pager.page, FlickRig.home);
    }, variant: _macOS);

    testWidgets('a twitch of a native trackpad settles back', (tester) async {
      final rig = await FlickRig.pump(tester);
      for (final moves in const [
        [-5.0],
        [-2.0, -3.0],
      ]) {
        await rig.play(rig.pan(moves));
        expect(rig.moved, 0, reason: '$moves');
      }
    }, variant: _macOS);

    testWidgets('a light pan over the strip never pages', (tester) async {
      final rig = await FlickRig.pump(tester);

      await rig.play(
        rig.pan(const [
          -4,
          -5,
          -6,
        ], over: tester.getCenter(find.byType(MediaViewerStrip))),
      );

      expect(rig.moved, 0);
    }, variant: _macOS);

    testWidgets('a finger that swipes while another drags a slider or pulls '
        'the viewer away never pages', (tester) async {
      final value = ValueNotifier(0.5);
      addTearDown(value.dispose);
      final rig = await FlickRig.pump(
        tester,
        page: FlickPage.pdf,
        window: _phone,
        previewers: [_SliderPreviewer(value)],
      );
      final slider = tester.getCenter(find.byType(Slider).hitTestable().first);
      for (final (at, move) in [
        (slider, const Offset(20, 0)),
        (const Offset(200, 250), const Offset(0, 20)),
      ]) {
        final held = await tester.startGesture(at, pointer: 1);
        for (var i = 0; i < 4; i++) {
          await held.moveBy(move);
          await tester.pump(const Duration(milliseconds: 16));
        }

        await rig.play(
          rig.drag([
            for (final move in largeFlick) -move,
          ], from: () => const Offset(350, 600)),
        );

        expect(rig.moved, 0, reason: '$move');
        await held.cancel();
        await rig.rest(const Duration(milliseconds: 500));
      }
      expect(value.value, greaterThan(0.5));
    });

    testWidgets('a zoomed item dragged a whole width past its bound reports no '
        'error', (tester) async {
      final rig = await FlickRig.pump(tester, window: _phone);
      rig.viewer.zoom.zoomIn();
      await rig.rest(const Duration(milliseconds: 600));

      final gesture = await tester.startGesture(
        const Offset(320, 550),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 40; i++) {
        await gesture.moveBy(const Offset(-40, 0));
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull, reason: 'move $i');
      }
      await gesture.up();
      await rig.rest(const Duration(milliseconds: 600));

      expect(rig.moved, 1);
    }, variant: _macOS);

    testWidgets('one turn of a mouse wheel that spins free for 2 s moves one '
        'item', (tester) async {
      final rig = await FlickRig.pump(tester);

      await rig.play([
        for (var i = 0; i < 120; i++)
          rig.wheel(
            i * flickFrame,
            const Offset(0, 40),
            kind: PointerDeviceKind.mouse,
          ),
      ]);

      expect(rig.moved, 1);
    });

    testWidgets('Shift with the mouse wheel pages from a text and never '
        'scrolls it', (tester) async {
      final rig = await FlickRig.pump(tester, page: FlickPage.text);
      final text = find.descendant(
        of: find.byType(MediaViewerPage),
        matching: find.byWidgetPredicate(
          (widget) => widget is Scrollable && widget.axis == Axis.vertical,
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await rig.play([
        rig.wheel(0, const Offset(0, 100), kind: PointerDeviceKind.mouse),
      ]);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(rig.moved, 1);
      await rig.goHome();
      expect(tester.state<ScrollableState>(text.first).position.pixels, 0);
    });

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('a ${kind.name} drag of a slider on a page moves the slider, '
          'and neither pages nor closes the viewer', (tester) async {
        final value = ValueNotifier(0.5);
        addTearDown(value.dispose);
        final rig = await FlickRig.pump(
          tester,
          page: FlickPage.pdf,
          previewers: [_SliderPreviewer(value)],
        );

        await _dragSlider(tester, kind);

        expect(value.value, greaterThan(0.55));
        expect(rig.moved, 0);
        expect(rig.pager.page, FlickRig.home);
        expect(find.byType(MediaViewer), findsOneWidget);
      });

      testWidgets(
        'a ${kind.name} drag of a slider among the controls moves the '
        'slider, and neither pages nor closes the viewer',
        (tester) async {
          final value = ValueNotifier(0.5);
          addTearDown(value.dispose);
          final pager = MediaViewerPagerController();
          addTearDown(pager.dispose);
          final swipe = MediaViewerSwipe(
            pager: pager,
            canPage: () => true,
            isLeavingItem: () => false,
            landOnAim: () {},
            pageBy: (_) => false,
          );
          addTearDown(swipe.dispose);
          var closes = 0;
          await tester.pumpWidget(
            MaterialApp(
              home: StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.dark,
                child: MediaViewerDismiss(
                  isEnabled: () => true,
                  onClose: () async => closes++,
                  stageBuilder: (stage) =>
                      MediaViewerSwipeArea(swipe: swipe, child: stage),
                  overlay: Align(
                    alignment: Alignment.bottomCenter,
                    child: _slider(value),
                  ),
                  child: MediaViewerPager(
                    controller: pager,
                    itemCount: 3,
                    onSettled: (_) {},
                    itemBuilder: (_, _) => const SizedBox.expand(),
                    indexOfPageKey: (_) => -1,
                  ),
                ),
              ),
            ),
          );

          await _dragSlider(tester, kind);

          expect(value.value, greaterThan(0.55));
          expect(pager.page, 0);
          expect(closes, 0);
        },
      );
    }

    testWidgets('screen reader: the scroll actions of the pages move one item '
        'each, after a zoom in and out as well', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = await FlickRig.pump(tester);
      // The strip scrolls too.
      int scrollers() =>
          find.semantics.byAction(SemanticsAction.scrollLeft).evaluate().length;
      final atRest = scrollers();
      rig.viewer.zoom.zoomIn();
      await rig.rest(const Duration(milliseconds: 500));
      expect(scrollers(), atRest - 1);
      rig.viewer.zoom.zoomOut();
      await rig.rest(const Duration(milliseconds: 500));
      expect(scrollers(), atRest);
      final pages = find.semantics.byAction(SemanticsAction.scrollLeft).first;

      tester.semantics.performAction(pages, SemanticsAction.scrollLeft);
      await rig.rest(const Duration(milliseconds: 500));
      expect(rig.moved, 1);

      tester.semantics.performAction(
        find.semantics.byAction(SemanticsAction.scrollRight).first,
        SemanticsAction.scrollRight,
      );
      await rig.rest(const Duration(milliseconds: 500));
      expect(rig.moved, 0);
      handle.dispose();
    });
  });
}

typedef _Run = List<FlickEvent> Function(
  FlickRig rig,
  int count, {
  required bool alternates,
});

typedef _Start = FlickEvent Function(FlickRig rig);
