// Proves, in code, on every target, the engine facts of the reorder handle:
//
// - the handle reads as its own button node, named by the built-in reorder
//   label, never merged into the row's node, on the target's semantics
//   engine;
// - a pick from the handle's menu is spoken through the list's live-region
//   leaf, as a screen-reader move is.
//
// This file forces `supportsAnnounce: false`, as the reorderable list's own
// leg does, so the live-region leaf is the path proven on every target.
//
// Code cannot judge whether TalkBack or VoiceOver actually speaks the text;
// a person listens for it in the device round.
//
//   flutter test integration_test/control/reorder_handle_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/control/reorder_handle_test.dart \
//     -d web-server --browser-name=chrome

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// A reorderable list of five 56 px rows, each ending in a reorder handle,
/// that applies every move it reports to its own `ids`.
class _HandleDemo extends StatefulWidget {
  const _HandleDemo();

  @override
  State<_HandleDemo> createState() => _HandleDemoState();
}

class _HandleDemoState extends State<_HandleDemo> {
  final ids = [0, 1, 2, 3, 4];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 320,
      child: ReorderableListViewLayout.builder(
        itemCount: ids.length,
        longPressDrag: false,
        moveAnnouncement: (position, count) => 'moved $position of $count',
        onReorderItem: (from, to) {
          setState(() => ids.insert(to, ids.removeAt(from)));
        },
        itemBuilder: (context, index) => SizedBox(
          key: ValueKey(ids[index]),
          height: 56,
          child: Row(
            children: [
              const Expanded(child: SizedBox()),
              StratumReorderHandle(key: ValueKey('handle ${ids[index]}')),
            ],
          ),
        ),
      ),
    );
  }
}

/// The `MaterialApp` the demo list builds in, over [controller]'s theme,
/// with `supportsAnnounce` forced false so the move goes through the
/// live-region leaf on every target.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(supportsAnnounce: false),
        child: child!,
      ),
    ),
  ),
  home: const Material(child: Center(child: _HandleDemo())),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('each handle reads its own button node, apart from its row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller));

    final buttons = find.semantics.byLabel('Reorder').evaluate();
    expect(buttons, hasLength(5));
    final row = tester.getSemantics(find.byKey(const ValueKey(2)));
    expect(buttons.map((node) => node.id), isNot(contains(row.id)));
    handle.dispose();
  });

  testWidgets('a pick from the handle menu is spoken through the live-region '
      'leaf', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller));

    await tester.tap(find.byKey(const ValueKey('handle 2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move up'));
    await tester.pumpAndSettle();

    expect(
      find.semantics.byLabel('moved 2 of 5').evaluate().single,
      isSemantics(isLiveRegion: true),
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
