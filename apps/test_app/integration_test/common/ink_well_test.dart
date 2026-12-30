import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding one focused [StratumInkWell] inside a page taller than the
/// screen. [onTap] counts the runs; [scroll] reads the page offset.
Widget _app(
  StratumThemeController controller,
  ScrollController scroll,
  VoidCallback onTap,
) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Material(
    child: SingleChildScrollView(
      controller: scroll,
      child: Column(
        children: [
          StratumInkWell(
            autofocus: true,
            onTap: onTap,
            child: const SizedBox(width: 200, height: 48),
          ),
          const SizedBox(height: 4000),
        ],
      ),
    ),
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'enter and space run the action on key up only, on a real engine',
    (tester) async {
      final controller = await StratumThemeController.preload();
      addTearDown(controller.dispose);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var taps = 0;
      await tester.pumpWidget(_app(controller, scroll, () => taps++));
      await tester.pump();

      const keys = [
        (LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter),
        (LogicalKeyboardKey.space, PhysicalKeyboardKey.space),
      ];
      for (final (key, physicalKey) in keys) {
        final before = taps;
        await tester.sendKeyDownEvent(key, physicalKey: physicalKey);
        await tester.pump();
        expect(taps, before);
        await tester.sendKeyUpEvent(key, physicalKey: physicalKey);
        await tester.pump();
        expect(taps, before + 1);
      }
    },
  );

  testWidgets('space leaves the page unscrolled on web', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(_app(controller, scroll, () {}));
    await tester.pump();

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.space,
      physicalKey: PhysicalKeyboardKey.space,
    );
    await tester.pump();
    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.space,
      physicalKey: PhysicalKeyboardKey.space,
    );
    await tester.pumpAndSettle();

    expect(scroll.offset, 0);
  }, skip: !kIsWeb);

  testWidgets('dpad center runs the action once on key up on android', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var taps = 0;
    await tester.pumpWidget(_app(controller, scroll, () => taps++));
    await tester.pump();

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.select,
      physicalKey: PhysicalKeyboardKey.select,
      platform: 'android',
    );
    await tester.pump();
    expect(taps, 0);
    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.select,
      physicalKey: PhysicalKeyboardKey.select,
      platform: 'android',
    );
    await tester.pump();

    expect(taps, 1);
  }, skip: kIsWeb || defaultTargetPlatform != TargetPlatform.android);

  testWidgets('keyboard and focus: arrow traversal skips a disabled surface in '
      'directional mode', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final first = FocusNode();
    final last = FocusNode();
    addTearDown(first.dispose);
    addTearDown(last.dispose);
    const box = SizedBox(width: 200, height: 48);
    await tester.pumpWidget(
      MaterialApp(
        // The web binds the arrow keys to scrolling, not to focus.
        shortcuts: {
          ...WidgetsApp.defaultShortcuts,
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              const DirectionalFocusIntent(TraversalDirection.down),
        },
        builder: (context, child) => StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(navigationMode: NavigationMode.directional),
            child: child!,
          ),
        ),
        home: Material(
          child: Column(
            children: [
              StratumInkWell(onTap: () {}, focusNode: first, child: box),
              StratumInkWell(onTap: () {}, disabled: true, child: box),
              StratumInkWell(onTap: () {}, focusNode: last, child: box),
            ],
          ),
        ),
      ),
    );
    first.requestFocus();
    await tester.pump();
    expect(first.hasPrimaryFocus, isTrue);

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.arrowDown,
      physicalKey: PhysicalKeyboardKey.arrowDown,
    );
    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.arrowDown,
      physicalKey: PhysicalKeyboardKey.arrowDown,
    );
    await tester.pump();

    expect(last.hasPrimaryFocus, isTrue);
  });
}
