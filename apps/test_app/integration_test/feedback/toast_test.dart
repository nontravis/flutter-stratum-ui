// Proves, on every engine and with no test seam, that a notice and an update
// of it are each spoken once: one announce event, or a live region on Android,
// which leaves no node behind for the screen reader to swipe to.
//
//   flutter test integration_test/feedback/toast_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/feedback/toast_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _showLabel = 'Upload';
const _shown = 'Information, Report, Uploading';
const _updated = 'Success, Report, Uploaded';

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

/// The labels of every live region under [node], itself included.
List<String> _liveRegionLabels(SemanticsNode node) {
  final data = node.getSemanticsData();
  final labels = [if (data.flagsCollection.isLiveRegion) data.label];
  node.visitChildren((child) {
    labels.addAll(_liveRegionLabels(child));
    return true;
  });
  return labels;
}

/// Records each live region as it enters the tree; it lasts one frame, so a
/// later look would miss it.
List<String> _liveRegionRecorder(WidgetTester tester) {
  final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
  final heard = <String>[];
  var live = <String>[];
  void look() {
    final now = _liveRegionLabels(owner.rootSemanticsNode!);
    heard.addAll(now.where((label) => !live.contains(label)));
    live = now;
  }

  owner.addListener(look);
  addTearDown(() => owner.removeListener(look));
  return heard;
}

bool get _isAndroidNative =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Expects [spoken], and nothing else since the last clear, to have been
/// spoken once by the way this platform takes.
void _expectSpokenOnce(
  String spoken, {
  required List<String> announced,
  required List<String> liveRegions,
}) {
  if (_isAndroidNative) {
    expect(liveRegions, [spoken]);
    expect(announced, isEmpty);
    return;
  }
  expect(liveRegions, isEmpty);
  // A desktop or a browser adds the shortcut hint to a new notice.
  expect(announced, [startsWith(spoken)]);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a notice and its update are each spoken once', (tester) async {
    final handle = tester.ensureSemantics();
    final announced = _announceRecorder(tester);
    // The view, not the surface alone, so the window and the app agree.
    tester.view.physicalSize =
        const Size(400, 800) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final themes = await StratumThemeController.preload(
      googleFontsTimeout: Duration.zero,
    );
    addTearDown(themes.dispose);
    late StratumToastController notice;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication.controlled(
          controller: themes,
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        ),
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => FilledButton(
                onPressed: () => notice = context.showToast(
                  title: 'Report',
                  message: 'Uploading',
                  kind: FeedbackState.info,
                  isBusy: true,
                ),
                child: const Text(_showLabel),
              ),
            ),
          ),
        ),
      ),
    );
    await binding.waitUntilFirstFrameRasterized;
    final liveRegions = _liveRegionRecorder(tester);

    await tester.tap(find.text(_showLabel));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Uploading'), findsOneWidget);
    _expectSpokenOnce(_shown, announced: announced, liveRegions: liveRegions);

    announced.clear();
    liveRegions.clear();
    notice.update(
      title: 'Report',
      message: 'Uploaded',
      kind: FeedbackState.positive,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Uploaded'), findsOneWidget);
    _expectSpokenOnce(_updated, announced: announced, liveRegions: liveRegions);
    expect(
      _liveRegionLabels(
        tester
            .binding
            .renderViews
            .single
            .owner!
            .semanticsOwner!
            .rootSemanticsNode!,
      ),
      isEmpty,
    );

    notice.close();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    handle.dispose();
  });
}
