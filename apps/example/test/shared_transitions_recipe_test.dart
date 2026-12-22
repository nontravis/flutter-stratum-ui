import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart' show ValueKey;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show FullWidgetState, StratumFocusBorder;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_example/recipes_home.dart';

/// A flight in the overlay that moves a tagged element between two pages.
final Finder _flight = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'SharedElementFlightView',
);

/// The page of a container transform growing out of its source.
final Finder _growth = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'SharedElementScreenView',
);

Finder _key(String name) => find.byKey(ValueKey(name));

/// Taps [name] and lets the route start moving, so a flight is in the overlay.
Future<void> _tapAndStart(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

/// Loads the recipe the home page lists as [name], as its entry does.
Future<RecipeEntry> _preloaded(WidgetTester tester, String name) async {
  final entry = recipeEntries.singleWhere((entry) => entry.name == name);
  final recipe = (await tester.runAsync(entry.load))!;
  return RecipeEntry(name: name, load: () async => recipe);
}

/// Runs the recipe [name] on its own, as it runs from its own entry.
Future<void> _standalone(WidgetTester tester, String name) async {
  final entry = recipeEntries.singleWhere((entry) => entry.name == name);
  await tester.pumpWidget((await tester.runAsync(entry.load))!);
  await tester.pumpAndSettle();
}

void main() {
  const navigator = 'Shared transitions with Navigator';
  for (final name in const [
    navigator,
    'Shared transitions with go_router',
    'Shared transitions with auto_route',
  ]) {
    group(name, () {
      testWidgets('a card and New open their pages by the tap action of a '
          'screen reader', (tester) async {
        final handle = tester.ensureSemantics();
        await _standalone(tester, name);

        for (final (key, page) in [
          ('item-0', 'detailPage'),
          ('compose', 'createPage'),
        ]) {
          final node = tester.getSemantics(_key(key));
          expect(node, isSemantics(isButton: true, hasTapAction: true));
          node.owner!.performAction(node.id, SemanticsAction.tap);
          await tester.pumpAndSettle();
          expect(_key(page), findsOneWidget, reason: key);
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        handle.dispose();
      });

      testWidgets('Tab shows the focus ring on a card', (tester) async {
        await _standalone(tester, name);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        final ring = tester.widget<StratumFocusBorder>(
          find.descendant(
            of: _key('item-0'),
            matching: find.byType(StratumFocusBorder),
          ),
        );
        expect(ring.state, FullWidgetState.focused);
      });

      testWidgets(
        'opens from the home page and shows an element flight and a container '
        'transform',
        (tester) async {
          final entry = await _preloaded(tester, name);
          await tester.pumpWidget(RecipesHomeApp(entries: [entry]));
          await tester.tap(find.text(name));
          await tester.pumpAndSettle();
          expect(_key('recipeList'), findsOneWidget);

          await _tapAndStart(tester, _key('item-0'));
          expect(_flight, findsOneWidget);
          await tester.pumpAndSettle();
          expect(_flight, findsNothing);
          expect(_key('detailPage'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(_key('detailPage'), findsNothing);

          await _tapAndStart(tester, _key('compose'));
          expect(_growth, findsOneWidget);
          await tester.pumpAndSettle();
          expect(_key('createPage'), findsOneWidget);
          await tester.fling(_key('createPage'), const Offset(0, 400), 2000);
          await tester.pumpAndSettle();
          expect(_key('createPage'), findsNothing);
          expect(_key('recipeList'), findsOneWidget);
        },
      );

      testWidgets('flies a tagged item from the nested stack into its page', (
        tester,
      ) async {
        final entry = await _preloaded(tester, name);
        await tester.pumpWidget(RecipesHomeApp(entries: [entry]));
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        expect(_key('outside'), findsOneWidget);

        await _tapAndStart(tester, _key('item-1'));

        expect(_flight, findsOneWidget);
        expect(_key('outside'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(_key('detailPage'), findsOneWidget);
        expect(find.text('Item 2'), findsWidgets);
        expect(_key('outside'), findsOneWidget);
      });
    });
  }

  testWidgets('system back on the detail page returns to the list inside the '
      'recipe', (tester) async {
    await _standalone(tester, navigator);
    await tester.tap(_key('item-0'));
    await tester.pumpAndSettle();
    expect(_key('detailPage'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(_key('detailPage'), findsNothing);
    expect(_key('recipeList'), findsOneWidget);
  });
}
