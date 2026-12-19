// Proves, on every engine and with no test seam, that an alert added after the
// first frame speaks once: one announce event where
// `MediaQuery.supportsAnnounceOf` is true (assertive for a warning on the web),
// or a live region on the node that reads it on Android. The cold start, where
// an alert present at the first build stays silent, is the e2e leg's: the test
// binding draws a frame before each test body.
//
//   flutter test integration_test/feedback/alert_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/feedback/alert_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/feedback/alert_announce.dart';

/// One `announce` message sent on the accessibility channel.
typedef _Heard = ({String message, int? assertiveness});

/// The assertiveness index the channel carries for an assertive announcement;
/// a polite one carries none.
const _assertive = 1;

const _spoken = 'Warning, $alertFixtureTitle, $alertFixtureDescription';

/// Records every `announce` message sent on the accessibility channel.
List<_Heard> _announceRecorder(WidgetTester tester) {
  final announced = <_Heard>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        final data = map['data'] as Map;
        announced.add((
          message: data['message'] as String,
          assertiveness: data['assertiveness'] as int?,
        ));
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

/// The labels of every live-region node under [node].
List<String> _liveRegionLabels(SemanticsNode node) {
  final data = node.getSemanticsData();
  final labels = [if (data.flagsCollection.isLiveRegion) data.label];
  node.visitChildren((child) {
    labels.addAll(_liveRegionLabels(child));
    return true;
  });
  return labels;
}

bool get _isAndroidNative =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> _open(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String fixtureId,
) async {
  await binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => binding.setSurfaceSize(null));
  final controller = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    FixtureApp(fixtureId: fixtureId, themeController: controller),
  );
}

/// Expects the alert to have spoken once: as a live region on the node that
/// reads it on Android, else as one announce event where the engine takes
/// them.
void _expectSpokenOnce(WidgetTester tester, List<_Heard> announced) {
  final root = tester
      .binding
      .renderViews
      .single
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  if (_isAndroidNative) {
    expect(_liveRegionLabels(root), [_spoken]);
    expect(announced, isEmpty);
    return;
  }
  expect(_liveRegionLabels(root), isEmpty);
  final context = tester.element(find.byType(StratumAlert));
  if (!MediaQuery.supportsAnnounceOf(context)) {
    expect(announced, isEmpty);
    return;
  }
  expect(announced.map((heard) => heard.message), [_spoken]);
  expect(announced.single.assertiveness, kIsWeb ? _assertive : isNull);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an alert added after the first frame is announced once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final announced = _announceRecorder(tester);
    await _open(binding, tester, 'feedback/alert_later');
    await binding.waitUntilFirstFrameRasterized;
    await tester.pump(const Duration(seconds: 1));
    expect(announced, isEmpty);

    await tester.tap(find.text(alertFixtureShowLabel));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    _expectSpokenOnce(tester, announced);
    handle.dispose();
  });
}
