// Proves, on every engine, what the platform decides of reading a chart: that
// under a real `MaterialApp`, whose root shortcuts own Tab and the arrow keys,
// the keys reach the chart; that a finger dragged sideways reads it while the
// swipe page and the list around it stay, and one dragged up scrolls the list;
// that the engine accepts the adjustable node; that the platform answers the
// haptic call; and that Enter picks for the chart and its tied entry. What a screen reader then says is out of reach of Dart, so
// the e2e leg owns that.
//
//   flutter test integration_test/display/chart_read_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/chart_read_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/display/chart_read.dart';

import '../common/support/physical_key.dart';

const _dragTime = Duration(milliseconds: 400);
const _hapticMethod = 'HapticFeedback.vibrate';

/// How long the platform may take to answer a call.
const _answerTime = Duration(seconds: 5);

final Finder _chart = find.byType(StratumLineChart);

/// The name of the chart's adjustable node.
final _reader = find.semantics.byLabel('Read values');

Future<void> _open(WidgetTester tester) async {
  final controller = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    FixtureApp(fixtureId: 'display/chart_read', themeController: controller),
  );
  await tester.pumpAndSettle();
}

Finder _readLine(int index) =>
    find.text('$chartReadFixtureReadPrefix ${chartReadFixtureWords(index)}');

final Finder _nothingRead = find.text(
  '$chartReadFixtureReadPrefix $chartReadFixtureNothingRead',
);

/// Keeps every haptic call that goes to the platform, with its answer.
List<Future<ByteData?>> _recordHaptics(WidgetTester tester) {
  final answers = <Future<ByteData?>>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  final codec = SystemChannels.platform.codec;
  messenger.allMessagesHandler = (channel, handler, message) {
    final answer = handler == null
        ? messenger.delegate.send(channel, message)
        : handler(message);
    if (channel == SystemChannels.platform.name &&
        codec.decodeMethodCall(message).method == _hapticMethod) {
      answers.add(answer!);
    }
    return answer;
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return answers;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('under a real app Tab and the arrow keys read the chart', (
    tester,
  ) async {
    await _open(tester);
    expect(_nothingRead, findsOneWidget);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_readLine(0), findsOneWidget);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_readLine(1), findsOneWidget);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_readLine(0), findsOneWidget);
  });

  testWidgets('a sideways drag reads while the page and the list stay, and a '
      'vertical one scrolls', (tester) async {
    await _open(tester);
    final chart = tester.getRect(_chart);

    await tester.timedDragFrom(
      chart.center + Offset(chart.width / 4, 0),
      Offset(-chart.width / 2, 0),
      _dragTime,
    );
    await tester.pumpAndSettle();
    expect(_nothingRead, findsNothing);
    expect(find.text('$chartReadFixturePagePrefix 1'), findsOneWidget);
    expect(find.text('$chartReadFixtureScrolledPrefix no'), findsOneWidget);
    expect(tester.getRect(_chart), chart);

    await tester.timedDragFrom(
      chart.center,
      Offset(0, -chart.height / 2),
      _dragTime,
    );
    await tester.pumpAndSettle();
    expect(find.text('$chartReadFixtureScrolledPrefix yes'), findsOneWidget);
    expect(_nothingRead, findsOneWidget);
  });

  testWidgets('the engine takes the adjustable node with no error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    tester.semantics.increase(_reader);
    await tester.pumpAndSettle();
    expect(_readLine(0), findsOneWidget);

    tester.semantics.increase(_reader);
    await tester.pumpAndSettle();
    expect(_readLine(1), findsOneWidget);

    tester.semantics.decrease(_reader);
    await tester.pumpAndSettle();
    expect(_readLine(0), findsOneWidget);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('a tap that reads gives a haptic call the platform answers, and '
      'reaches the card around the chart', (tester) async {
    await _open(tester);
    final answers = _recordHaptics(tester);

    await tester.tapAt(tester.getCenter(_chart));
    await tester.pumpAndSettle();
    expect(answers, hasLength(1));
    expect(_nothingRead, findsNothing);
    expect(find.text('$chartReadFixtureCardTapsPrefix 1'), findsOneWidget);

    // No bytes is the answer of a platform that has no haptics; an error in
    // the bytes throws here.
    final answer = await answers.single.timeout(_answerTime);
    if (answer != null) {
      SystemChannels.platform.codec.decodeEnvelope(answer);
    }
  });

  testWidgets('under a real app Enter picks, and the entry shows it', (
    tester,
  ) async {
    await _open(tester);
    expect(_entryBorder(chartReadFixtureDayEntry), findsNothing);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
    for (var day = 0; day <= chartReadFixtureEntryDay; day++) {
      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      find.text(
        '$chartReadFixturePickedPrefix '
        '${chartReadFixtureWords(chartReadFixtureEntryDay)}',
      ),
      findsOneWidget,
    );
    expect(_entryBorder(chartReadFixtureDayEntry), findsOneWidget);
    expect(_entryBorder(chartReadFixtureLine), findsNothing);
  });
}

/// The border that only the legend entry of the picked item draws.
Finder _entryBorder(String label) => find.descendant(
  of: find.widgetWithText(StratumChartLegend, label),
  matching: find.byWidgetPredicate(
    (widget) => switch (widget) {
      DecoratedBox(decoration: BoxDecoration(border: _?)) => true,
      _ => false,
    },
  ),
);
