// Proves, on every engine, that the loading widgets send a screen reader one
// announcement per change: the start, the result, and the start again on
// retry, and none per value tick.
//
//   flutter test integration_test/feedback/loading_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/feedback/loading_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/feedback/loading_host.dart';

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

/// Opens [fixtureId] at a window that holds every button, and returns the
/// announcements it sends from now on.
Future<List<String>> _open(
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
  final announced = _announceRecorder(tester);
  await tester.pumpWidget(
    FixtureApp(fixtureId: fixtureId, themeController: controller),
  );
  return announced;
}

/// Taps the button labeled [label] and lets the frame, its post-frame
/// callbacks, and the fill animation run.
Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

const _progressFixtures = [
  'feedback/loading_spinner',
  'feedback/loading_bar',
  'feedback/loading_indeterminate_bar',
  'feedback/loading_segmented_bar',
  'feedback/loading_buffering_bar',
];

/// The fixtures whose value moves, so a tick can be tried on them.
const _valueFixtures = [
  'feedback/loading_spinner',
  'feedback/loading_bar',
  'feedback/loading_segmented_bar',
  'feedback/loading_buffering_bar',
];

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final fixtureId in _progressFixtures) {
    group(fixtureId, () {
      testWidgets('announces nothing before it shows', (tester) async {
        final announced = await _open(binding, tester, fixtureId);
        expect(announced, isEmpty);
      });

      testWidgets('announces the start once when it shows', (tester) async {
        final announced = await _open(binding, tester, fixtureId);
        await _press(tester, loadingFixtureStartLabel);
        expect(announced, ['Loading']);
        expect(tester.takeException(), isNull);
      });

      testWidgets('announces the failed result once', (tester) async {
        final announced = await _open(binding, tester, fixtureId);
        await _press(tester, loadingFixtureStartLabel);
        await _press(tester, loadingFixtureFailLabel);
        expect(announced, ['Loading', 'Failed']);
      });

      testWidgets('announces the done result once', (tester) async {
        final announced = await _open(binding, tester, fixtureId);
        await _press(tester, loadingFixtureStartLabel);
        await _press(tester, loadingFixtureSucceedLabel);
        expect(announced, ['Loading', 'Done']);
      });

      testWidgets('announces the start again on retry', (tester) async {
        final announced = await _open(binding, tester, fixtureId);
        await _press(tester, loadingFixtureStartLabel);
        await _press(tester, loadingFixtureFailLabel);
        await _press(tester, loadingFixtureRetryLabel);
        expect(announced, ['Loading', 'Failed', 'Loading']);
      });
    });
  }

  for (final fixtureId in _valueFixtures) {
    testWidgets('$fixtureId announces nothing for a value tick', (
      tester,
    ) async {
      final announced = await _open(binding, tester, fixtureId);
      await _press(tester, loadingFixtureStartLabel);
      for (var tick = 0; tick < 3; tick++) {
        await _press(tester, loadingFixtureTickLabel);
      }
      expect(announced, ['Loading']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('feedback/loading_more announces its built-in label once when '
      'it shows', (tester) async {
    final announced = await _open(binding, tester, 'feedback/loading_more');
    expect(announced, isEmpty);

    await _press(tester, loadingFixtureStartLabel);
    expect(announced, ['Loading more']);
    expect(tester.takeException(), isNull);
  });
}
