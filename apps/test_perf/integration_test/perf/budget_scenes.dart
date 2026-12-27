// ignore_for_file: implementation_imports

import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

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

Future<void> _openAndCloseTransition(WidgetTester tester) => _openAndClose(
  tester,
  navigator: SharedTransitions.navigatorKey,
  opener: SharedTransitions.firstCard,
  page: SharedTransitions.detailPage,
);

/// Scenes traced once against the frame budget alone. No ABBA run holds
/// them: the frozen baseline has no flight and no media ground to compare
/// with.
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
    drive: (tester) => scrollFor(tester, traceWindow),
    currentOnly: true,
  ),
];
