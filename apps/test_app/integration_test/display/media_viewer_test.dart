// Proves, on every engine, that the open media viewer is one route that scopes
// and names itself `Media viewer`, hides the page behind it from the semantics
// tree, and keeps Tab inside it; that a file page and the cannot-preview card
// read their names; that a ready action ends in its Toast; and that the delete
// prompt takes focus on Cancel over the viewer and removes the item. What the operating system's accessibility tree
// and a screen reader then do with that is out of reach of Dart, so the e2e leg
// owns it.
//
//   flutter test integration_test/display/media_viewer_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/media_viewer_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/display/media_viewer.dart';

import '../common/support/physical_key.dart';

/// More Tab presses than one cycle of the viewer's controls, so a leak shows.
const _tabs = 24;

/// The chrome buttons in the order Tab walks them; the thumbnails follow.
const _chromeOrder = ['Close', 'Zoom out', 'Zoom in', 'Previous', 'Next'];

Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: MediaViewerFixture()),
);

Future<void> _pumpFixture(WidgetTester tester) async {
  final controller = await StratumThemeController.preload();
  addTearDown(controller.dispose);
  await tester.pumpWidget(_app(controller));
  await tester.pump();
}

Future<void> _openViewer(WidgetTester tester) async {
  await tester.tap(find.text(mediaViewerFixtureOpenLabel));
  await tester.pumpAndSettle();
}

Future<void> _openFiles(WidgetTester tester) async {
  await tester.tap(find.text(mediaViewerFixtureOpenFilesLabel));
  await tester.pumpAndSettle();
}

/// Pumps past a press whose button spins, so nothing would settle.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The chrome button under the focused control, or null for any other.
String? _focusedChrome() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null || !focus.hasPrimaryFocus) return null;
  for (final label in _chromeOrder) {
    final finder = find.bySemanticsLabel(label);
    if (finder.evaluate().isEmpty) continue;
    if (_rectOf(finder.first).inflate(1).contains(focus.rect.center)) {
      return label;
    }
  }
  return null;
}

Rect _rectOf(Finder finder) {
  final box = finder.evaluate().first.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the open viewer scopes and names the route, and the page '
      'behind it leaves the semantics tree', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    expect(find.bySemanticsLabel(mediaViewerFixtureOpenLabel), findsOneWidget);
    expect(
      find.bySemanticsLabel(mediaViewerFixturePageControlLabel),
      findsOneWidget,
    );
    await _openViewer(tester);

    final route = tester.getSemantics(find.bySemanticsLabel('Media viewer'));
    final flags = route.getSemanticsData().flagsCollection;
    expect(flags.scopesRoute, isTrue);
    expect(flags.namesRoute, isTrue);
    expect(find.semantics.byLabel(mediaViewerFixtureOpenLabel), findsNothing);
    expect(
      find.semantics.byLabel(mediaViewerFixturePageControlLabel),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Tab walks the viewer controls in order, wraps to Close, and '
      'never reaches the page behind it', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openViewer(tester);
    final pageRoute = ModalRoute.of(
      tester.element(
        find.text(mediaViewerFixtureOpenLabel, skipOffstage: false),
      ),
    )!;
    expect(pageRoute.isCurrent, isFalse);

    final walked = <String>[?_focusedChrome()];
    var thumbnailsAfterNext = 0;
    for (var press = 0; press < _tabs; press++) {
      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus;
      expect(focus, isNotNull);
      final route = ModalRoute.of(focus!.context!)!;
      expect(
        route,
        isNot(same(pageRoute)),
        reason: 'Tab $press left the viewer',
      );
      expect(route.isCurrent, isTrue);
      final chrome = _focusedChrome();
      if (chrome == null) {
        if (walked.contains('Next')) thumbnailsAfterNext++;
      } else if (chrome == 'Close' && walked.contains('Next')) {
        break;
      } else {
        walked.add(chrome);
      }
    }

    final order = [
      for (final label in _chromeOrder)
        if (walked.contains(label)) label,
    ];
    expect(walked, order, reason: 'chrome buttons out of order');
    expect(walked, containsAll(['Close', 'Zoom in', 'Next']));
    expect(thumbnailsAfterNext, greaterThan(0), reason: 'no thumbnail focus');
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a file page and the cannot-preview card read their place and '
      'the name of the file', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openFiles(tester);

    expect(find.bySemanticsLabel(RegExp('File 1 of 2')), findsWidgets);
    expect(
      find.semantics.byLabel(mediaViewerFixtureOpenFilesLabel),
      findsNothing,
    );
    await tester.tap(find.bySemanticsLabel('Next').first);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp('File 2 of 2')), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp(mediaViewerFixtureCardFile)),
      findsWidgets,
    );
    expect(find.text('Cannot preview'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a ready action runs from its button and ends in its Toast', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openFiles(tester);

    await tester.tap(find.bySemanticsLabel(mediaViewerFixtureKeepLabel).first);
    await _pumpFrames(tester);

    expect(find.text(mediaViewerFixtureKeptText), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('the delete prompt hides the viewer from the semantics tree, '
      'takes focus on Cancel, and removes the item once confirmed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openFiles(tester);
    await tester.tap(find.bySemanticsLabel('Delete').first);
    await _pumpFrames(tester);

    expect(find.text('Delete this item?'), findsOneWidget);
    expect(find.semantics.byLabel(mediaViewerFixtureKeepLabel), findsNothing);
    final focus = FocusManager.instance.primaryFocus!;
    expect(
      _rectOf(find.text('Cancel')).inflate(24).contains(focus.rect.center),
      isTrue,
      reason: 'focus is on $focus',
    );
    await tester.tap(find.widgetWithText(StratumButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this item?'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('File 1 of 1')), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp(mediaViewerFixtureCardFile)),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
