// Proves, on every engine, that a pressable avatar's tap area is exactly its
// box with the engine's own hit testing and pointer path, and that a network
// picture the engine fails to load leaves the initials and the label.
//
//   flutter test integration_test/display/avatar_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/avatar_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/display/avatar.dart';

/// How long the failed picture load gets to reach the avatar.
const _loadWindow = Duration(seconds: 3);

/// One step of the wait for the failed load.
const _step = Duration(milliseconds: 100);

Future<void> _openFixture(WidgetTester tester) async {
  final controller = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    FixtureApp(fixtureId: 'display/avatar', themeController: controller),
  );
  await tester.pump();
}

Finder get _tinyAvatar => find.byWidgetPredicate(
  (widget) => widget is StratumCircleAvatar && widget.name == avatarFixtureName,
);

Finder get _brokenAvatar => find.byWidgetPredicate(
  (widget) =>
      widget is StratumCircleAvatar && widget.name == avatarFixtureBrokenName,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a tap at the edge inside a tiny pressable avatar presses it, '
      'and a tap 2 px outside its box does not', (tester) async {
    await _openFixture(tester);
    expect(tester.getSize(_tinyAvatar), const Size.square(16));

    // Each press changes the count line's width, which moves the avatar, so
    // every tap is aimed from the box as it is now.
    Future<void> tapBeside(Offset Function(Rect box) at) async {
      await tester.tapAt(at(tester.getRect(_tinyAvatar)));
      await tester.pump();
    }

    for (final at in <Offset Function(Rect)>[
      (box) => Offset(box.left + 1, box.center.dy),
      (box) => Offset(box.right - 1, box.center.dy),
      (box) => Offset(box.center.dx, box.top + 1),
      (box) => Offset(box.center.dx, box.bottom - 1),
    ]) {
      await tapBeside(at);
    }
    expect(find.text('Presses: 4'), findsOneWidget);

    for (final at in <Offset Function(Rect)>[
      (box) => Offset(box.left - 2, box.center.dy),
      (box) => Offset(box.right + 2, box.center.dy),
      (box) => Offset(box.center.dx, box.top - 2),
      (box) => Offset(box.center.dx, box.bottom + 2),
    ]) {
      await tapBeside(at);
    }
    expect(find.text('Presses: 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a network picture that fails keeps the initials and the '
      'label', (tester) async {
    final handle = tester.ensureSemantics();
    await _openFixture(tester);
    for (var waited = Duration.zero; waited < _loadWindow; waited += _step) {
      await tester.pump(_step);
    }

    final initials = find.descendant(
      of: _brokenAvatar,
      matching: find.text(avatarFixtureBrokenInitials),
    );
    expect(initials, findsOneWidget);
    expect(
      find.descendant(of: _brokenAvatar, matching: find.byType(RawImage)),
      findsNothing,
    );
    expect(find.bySemanticsLabel(avatarFixtureBrokenName), findsOneWidget);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
