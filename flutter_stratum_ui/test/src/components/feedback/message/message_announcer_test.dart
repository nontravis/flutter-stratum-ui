import 'package:flutter/semantics.dart' show Assertiveness;
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../message_announce_helpers.dart';

const _message = 'Warning, Sync stopped, The last sync did not finish.';

/// An Apple platform, where an alert is spoken as an announce event.
const _ios = TargetPlatformVariant({TargetPlatform.iOS});

Widget _announcer({
  String message = _message,
  FeedbackState kind = FeedbackState.warning,
  bool? announce,
}) => MessageAnnouncer(
  message: message,
  kind: kind,
  announce: announce,
  builder: (context, {required liveRegion}) => Semantics(
    container: true,
    liveRegion: liveRegion,
    label: message,
    child: const SizedBox(width: 100, height: 20),
  ),
);

void main() {
  testWidgets(
    'speaks an alert that appears after its route finished opening, once',
    (tester) async {
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(_announcer());
      await rig.showOnSecondScreen(_announcer(message: 'A new description'));

      expect(rig.announced.map((announcement) => announcement.message), [
        _message,
      ]);
    },
    variant: _ios,
  );

  testWidgets('stays silent for an alert on a route that is still opening', (
    tester,
  ) async {
    final rig = AnnounceRig(tester);
    await rig.start();
    await rig.pushSecondScreen(settle: false);

    await rig.showOnSecondScreen(_announcer());
    await tester.pumpAndSettle();

    expect(rig.announced, isEmpty);
  }, variant: _ios);

  testWidgets("stays silent for an alert on the app's first screen", (
    tester,
  ) async {
    final rig = AnnounceRig(tester);
    debugFirstFrameDrawn = () => false;
    rig.firstScreen.value = _announcer();

    await rig.start();
    await tester.pumpAndSettle();

    expect(rig.announced, isEmpty);
  }, variant: _ios);

  testWidgets('speaks at first build when the Developer turns announcing on', (
    tester,
  ) async {
    final rig = AnnounceRig(tester);
    debugFirstFrameDrawn = () => false;
    rig.firstScreen.value = _announcer(announce: true);

    await rig.start();

    expect(rig.announced.map((announcement) => announcement.message), [
      _message,
    ]);
  }, variant: _ios);

  testWidgets(
    'stays silent after the screen opened when the Developer turns announcing '
    'off',
    (tester) async {
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(_announcer(announce: false));

      expect(rig.announced, isEmpty);
    },
    variant: _ios,
  );

  testWidgets('speaks once when a later alert moves in the tree', (
    tester,
  ) async {
    final rig = AnnounceRig(tester);
    final key = GlobalKey();
    await rig.start();
    await rig.pushSecondScreen();

    await rig.showOnSecondScreen(
      Column(
        children: [
          SizedBox(key: const ValueKey('a'), child: _keyed(key)),
          const SizedBox(key: ValueKey('b')),
        ],
      ),
    );
    await rig.showOnSecondScreen(
      Column(
        children: [
          const SizedBox(key: ValueKey('a')),
          SizedBox(key: const ValueKey('b'), child: _keyed(key)),
        ],
      ),
    );

    expect(rig.announced, hasLength(1));
  }, variant: _ios);

  group('a lazily built list row', () {
    Widget list(ScrollController controller, {bool? announce}) => SizedBox(
      height: 200,
      child: ListView.builder(
        controller: controller,
        itemExtent: 50,
        itemCount: 40,
        itemBuilder: (_, index) =>
            _announcer(message: 'Row $index', announce: announce),
      ),
    );

    testWidgets('speaks each time the row is built when announcing is left '
        'to the route', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(list(controller));
      final atMount = rig.announced.length;
      controller.jumpTo(1500);
      await tester.pump();
      await tester.pump();

      expect(atMount, greaterThan(0));
      expect(rig.announced.length, greaterThan(atMount));
    }, variant: _ios);

    testWidgets('stays silent when the Developer turns announcing off', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(list(controller, announce: false));
      controller.jumpTo(1500);
      await tester.pump();
      await tester.pump();
      controller.jumpTo(0);
      await tester.pump();
      await tester.pump();

      expect(rig.announced, isEmpty);
    }, variant: _ios);
  });

  test('picks the assertiveness for each kind on the web and elsewhere', () {
    final assertiveness = {
      for (final isWeb in [true, false])
        for (final kind in FeedbackState.values)
          (isWeb: isWeb, kind: kind): messageAssertiveness(
            isWeb: isWeb,
            kind: kind,
          ),
    };

    expect(assertiveness, {
      (isWeb: true, kind: FeedbackState.negative): Assertiveness.assertive,
      (isWeb: true, kind: FeedbackState.warning): Assertiveness.assertive,
      (isWeb: true, kind: FeedbackState.info): Assertiveness.polite,
      (isWeb: true, kind: FeedbackState.positive): Assertiveness.polite,
      for (final kind in FeedbackState.values)
        (isWeb: false, kind: kind): Assertiveness.polite,
    });
  });

  testWidgets(
    'marks a later alert as a live region on Android and sends no announce '
    'event',
    (tester) async {
      final handle = tester.ensureSemantics();
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(_announcer());

      final node = tester.getSemantics(find.bySemanticsLabel(_message));
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, isTrue);
      expect(data.label, _message);
      expect(rig.announced, isEmpty);
      handle.dispose();
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'drops the live region on Android once the first label went out, so a '
    'text change speaks nothing more',
    (tester) async {
      final handle = tester.ensureSemantics();
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();
      await rig.showOnSecondScreen(_announcer());
      await tester.pumpAndSettle();

      await rig.showOnSecondScreen(_announcer(message: 'A new description'));
      await tester.pumpAndSettle();

      final node = tester.getSemantics(
        find.bySemanticsLabel('A new description'),
      );
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isFalse);
      expect(rig.announced, isEmpty);
      handle.dispose();
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'marks no live region on Android for an alert on the first screen',
    (tester) async {
      final handle = tester.ensureSemantics();
      final rig = AnnounceRig(tester);
      debugFirstFrameDrawn = () => false;
      rig.firstScreen.value = _announcer();

      await rig.start();

      final node = tester.getSemantics(find.bySemanticsLabel(_message));
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isFalse);
      handle.dispose();
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}

Widget _keyed(GlobalKey key) => KeyedSubtree(key: key, child: _announcer());
