// Proves, on every engine and with no test seam, that an alert whose text
// changed while loading is spoken once when loading ends: one announce event
// where `MediaQuery.supportsAnnounceOf` is true, or a live region on Android.
//
//   flutter test integration_test/feedback/alert_modal_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/feedback/alert_modal_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/feedback/alert_modal.dart';

const _spoken =
    '$alertModalFixtureFailedTitle, $alertModalFixtureFailedDescription';

/// Records every `announce` message sent on the accessibility channel.
List<String> _announceRecorder(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

/// Whether a live region labelled [label] is [node] or under it.
bool _holdsLiveRegion(SemanticsNode node, String label) {
  final data = node.getSemanticsData();
  if (data.flagsCollection.isLiveRegion && data.label == label) return true;
  var found = false;
  node.visitChildren((child) {
    found = _holdsLiveRegion(child, label);
    return !found;
  });
  return found;
}

/// Counts, from now on, each time a live region labelled [label] enters the
/// tree; it lasts one frame, so a later look would miss it.
int Function() _liveRegionCounter(WidgetTester tester, String label) {
  final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
  var entries = 0;
  var isShown = false;
  void look() {
    final shows = _holdsLiveRegion(owner.rootSemanticsNode!, label);
    if (shows && !isShown) entries++;
    isShown = shows;
  }

  owner.addListener(look);
  addTearDown(() => owner.removeListener(look));
  return () => entries;
}

bool get _isAndroidNative =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a text changed while loading is spoken once when it ends', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final announced = _announceRecorder(tester);
    await binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => binding.setSurfaceSize(null));
    final controller = await StratumThemeController.preload(
      googleFontsTimeout: Duration.zero,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      FixtureApp(
        fixtureId: 'feedback/alert_modal',
        themeController: controller,
      ),
    );
    final liveRegions = _liveRegionCounter(tester, _spoken);

    await tester.tap(find.text(alertModalFixtureFailLabel));
    // The fixture's own timers run on the real clock.
    const step = Duration(milliseconds: 500);
    final limit =
        alertModalFixtureStartDelay +
        alertModalFixtureReadTime +
        alertModalFixtureLoadingTime +
        const Duration(seconds: 10);
    for (
      var waited = Duration.zero;
      find.text(alertModalFixtureFailedTitle).evaluate().isEmpty;
      waited += step
    ) {
      expect(waited, lessThan(limit), reason: 'the failed text never showed');
      await tester.pump(step);
    }
    await tester.pump(const Duration(seconds: 1));

    final context = tester.element(find.byType(StratumAlertModal));
    if (_isAndroidNative) {
      expect(liveRegions(), 1);
      expect(announced, isEmpty);
    } else {
      expect(liveRegions(), 0);
      expect(announced, [if (MediaQuery.supportsAnnounceOf(context)) _spoken]);
    }
    handle.dispose();
  });
}
