// ignore_for_file: implementation_imports

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widgets/chart_reading.dart';
import '../widgets/media_ground_cards.dart';
import '../widgets/shared_flight.dart';
import '../widgets/shared_transitions.dart';
import 'perf_host.dart';
import 'perf_scene.dart';

/// How long each half of a push-and-pop cycle runs: a flight takes the
/// theme's normal motion level and a container transform its slow level,
/// both of which end inside it.
const _flightTime = Duration(milliseconds: 500);

/// A drag that closes a page: [_dragSteps] moves of [_dragStep] px, one per
/// [_dragFrame], past a sixth of any window's height.
const _dragSteps = 12;
const _dragStep = 30.0;
const _dragFrame = Duration(milliseconds: 16);

/// One step of the media ground drive: [_scrollStep] px in [_scrollTime], at
/// the catalog's 4000 px a second, then [_readRest] at rest, past the quiet
/// wait, one read a frame, and the fade. Two steps down and the way back fill
/// [traceWindow].
const _scrollStep = 600.0;
const _scrollTime = Duration(milliseconds: 150);
const _readRest = Duration(milliseconds: 700);

/// A wait shorter than any frame, so a pump ends at the next one and a drive
/// that pumps by it moves once a frame.
const _nextFrame = Duration(milliseconds: 4);

/// The longest an open or a close may take before its page state is asserted:
/// a slow frame stretches a motion, so the wait is bounded, not exact.
final _settleLimit = _flightTime * 4;

/// Pumps one motion length, then single frames until [page] is present (or
/// gone, when [present] is false) or [_settleLimit] passes; asserts that state
/// and returns the time waited.
///
/// The live binding's `pump(duration)` waits that long on the wall clock, so
/// a fixed wait ends before the motion does whenever a frame runs late.
Future<Duration> _settle(
  WidgetTester tester,
  Finder page, {
  required bool present,
}) async {
  await tester.pump(_flightTime);
  var waited = _flightTime;
  while (waited < _settleLimit && tester.any(page) != present) {
    await tester.pump(_dragFrame);
    waited += _dragFrame;
  }
  expect(page, present ? findsOneWidget : findsNothing);
  return waited;
}

/// Taps [opener] to push [page] on the navigator keyed [navigator] and pops
/// it back, in a loop over [traceWindow].
Future<void> _openAndClose(
  WidgetTester tester, {
  required Key navigator,
  required Key opener,
  required Key page,
}) async {
  final state = tester.state<NavigatorState>(find.byKey(navigator));
  final pageFinder = find.byKey(page);
  var elapsed = Duration.zero;
  while (elapsed < traceWindow) {
    await tester.tap(find.byKey(opener));
    elapsed += await _settle(tester, pageFinder, present: true);
    unawaited(state.maybePop());
    elapsed += await _settle(tester, pageFinder, present: false);
  }
}

/// Opens the container page and drags it closed, in a loop over
/// [traceWindow].
Future<void> _openAndDragClosed(WidgetTester tester) async {
  var elapsed = Duration.zero;
  while (elapsed < traceWindow) {
    await tester.tap(find.byKey(SharedTransitions.firstCard));
    // A drag starts only on a page at rest: the push frame, then the open.
    await tester.pump(_dragFrame);
    final page = find.byKey(SharedTransitions.detailPage);
    elapsed += await _settle(tester, page, present: true);
    final finger = await tester.startGesture(tester.getCenter(page));
    for (var step = 0; step < _dragSteps; step++) {
      await finger.moveBy(const Offset(0, _dragStep));
      await tester.pump(_dragFrame);
    }
    await finger.up();
    // The release pops the route after the frame that ends the drag.
    await tester.pump(_dragFrame);
    elapsed += await _settle(tester, page, present: false);
    elapsed += _dragFrame * (_dragSteps + 2);
  }
}

/// Scrolls the list two steps down with a rest after each, so the cards that
/// came on screen are read inside the window, then back up.
///
/// A rest waits on a timer, not on a pump, so it asks for no frame of its own.
Future<void> _scrollAndRest(WidgetTester tester) async {
  final position = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  for (var step = 1; step <= 2; step++) {
    await position.animateTo(
      _scrollStep * step,
      duration: _scrollTime,
      curve: Curves.linear,
    );
    await Future<void>.delayed(_readRest);
  }
  await position.animateTo(0, duration: _scrollTime * 2, curve: Curves.linear);
}

/// Drags a finger across the chart and back over [traceWindow]. Where it is
/// follows the clock, so every run takes the same path at any refresh rate.
///
/// It comes down at the middle, inside the plot; a drag then reads wherever it
/// goes, and past an end of the plot it reads the end date.
Future<void> _dragAcrossAndBack(WidgetTester tester) async {
  final chart = tester.getRect(find.byType(StratumLineChart));
  final start = chart.centerLeft;
  final finger = await tester.startGesture(chart.center);
  await finger.moveTo(start);
  final began = tester.binding.clock.now();
  var progress = 0.0;
  while (progress < 1) {
    await tester.pump(_nextFrame);
    final elapsed = tester.binding.clock.now().difference(began);
    progress = math.min(1, elapsed.inMicroseconds / traceWindow.inMicroseconds);
    final reach = 1 - (2 * progress - 1).abs();
    await finger.moveTo(start.translate(chart.width * reach, 0));
  }
  await finger.up();
}

Future<void> _openAndCloseTransition(WidgetTester tester) => _openAndClose(
  tester,
  navigator: SharedTransitions.navigatorKey,
  opener: SharedTransitions.firstCard,
  page: SharedTransitions.detailPage,
);

/// Scenes traced once against the frame budget alone. No ABBA run holds
/// them: the frozen baseline has no flight, media ground, or chart that reads
/// to compare with.
final budgetScenes = <PerfScene>[
  PerfScene(
    'S10-flight',
    build: (kit) => SharedFlight(kit: kit),
    drive: (tester) => _openAndClose(
      tester,
      navigator: SharedFlight.navigatorKey,
      opener: SharedFlight.firstThumbnail,
      page: SharedFlight.detailPage,
    ),
    currentOnly: true,
  ),
  PerfScene(
    'S11-crossfade',
    build: (kit) =>
        SharedTransitions(kit: kit, kind: SharedTransitionKind.crossfade),
    drive: _openAndCloseTransition,
    currentOnly: true,
  ),
  PerfScene(
    'S12-container',
    build: (kit) =>
        SharedTransitions(kit: kit, kind: SharedTransitionKind.container),
    drive: _openAndCloseTransition,
    currentOnly: true,
  ),
  PerfScene(
    'S13-container-drag',
    build: (kit) =>
        SharedTransitions(kit: kit, kind: SharedTransitionKind.containerDrag),
    drive: _openAndDragClosed,
    currentOnly: true,
  ),
  PerfScene(
    'S14-media-ground',
    build: (kit) => MediaGroundCards(kit: kit),
    drive: _scrollAndRest,
    currentOnly: true,
  ),
  PerfScene(
    'S15-chart-read',
    build: (kit) => ChartReading(kit: kit),
    drive: _dragAcrossAndBack,
    currentOnly: true,
  ),
];
