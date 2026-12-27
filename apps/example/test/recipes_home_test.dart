import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart' show GoRouter;
// The splash of a recipe loads widget settings over `shared_preferences`, and
// the multi-step form keeps its draft there.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stratum_ui_example/deep_link_recipe.dart';
import 'package:stratum_ui_example/focus_demo.dart';
import 'package:stratum_ui_example/interaction_demo.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_flow.dart';
import 'package:stratum_ui_example/membership/membership_recipe.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';
import 'package:stratum_ui_example/recipes_home.dart';
import 'package:stratum_ui_example/remote_theme_demo.dart';
import 'package:stratum_ui_example/screen_reader_demo.dart';
import 'package:stratum_ui_example/shared_transitions/auto_route_recipe.dart';
import 'package:stratum_ui_example/shared_transitions/go_router_recipe.dart';
import 'package:stratum_ui_example/shared_transitions/navigator_recipe.dart';
import 'package:stratum_ui_example/transition_demo.dart';
import 'package:stratum_ui_example/typography_demo.dart';
import 'package:stratum_ui_example/web_view_demo.dart';

import 'support/pump_until.dart';

const _recipeNames = [
  'Web view demo',
  'Typography demo',
  'Keyboard focus demo',
  'Hover and focus demo',
  'Screen reader demo',
  'Page transition demo',
  'Remote theme recipe',
  'Deep link recipe',
  'Multi-step form recipe',
  'Shared transitions with Navigator',
  'Shared transitions with go_router',
  'Shared transitions with auto_route',
];

const _recipeTypes = <String, Type>{
  'Web view demo': StratumWebViewExampleApp,
  'Typography demo': TypographyDemoApp,
  'Keyboard focus demo': FocusDemoApp,
  'Hover and focus demo': InteractionDemoApp,
  'Screen reader demo': ScreenReaderDemoApp,
  'Page transition demo': TransitionDemoApp,
  'Remote theme recipe': RemoteThemeDemoApp,
  'Deep link recipe': DeepLinkRecipeApp,
  'Multi-step form recipe': MembershipRecipeApp,
  'Shared transitions with Navigator': NavigatorSharedTransitionsApp,
  'Shared transitions with go_router': GoRouterSharedTransitionsApp,
  'Shared transitions with auto_route': AutoRouteSharedTransitionsApp,
};

const _personal = PersonalAnswers(
  fullName: 'Ann Example',
  nationalId: '1234567890123',
  address: '1 Sample Road',
  phone: '0800000000',
);

/// A stand-in whose sends wait for [hold].
class _HeldServer extends MembershipServerStandIn {
  _HeldServer({required super.now});

  Completer<void>? hold;

  @override
  Future<void> submit({
    required String accountId,
    required String draftId,
    required InterestAnswers interests,
    required PersonalAnswers personal,
    required String password,
  }) async {
    await hold?.future;
    await super.submit(
      accountId: accountId,
      draftId: draftId,
      interests: interests,
      personal: personal,
      password: password,
    );
  }
}

/// A recipe app of its own, as every recipe is, with one focused control.
Widget _recipeApp() => MaterialApp(
  home: Scaffold(
    body: Center(
      child: TextButton(
        autofocus: true,
        onPressed: () {},
        child: const Text('Opened recipe'),
      ),
    ),
  ),
);

Future<void> _openRecipe(WidgetTester tester) async {
  await tester.pumpWidget(
    RecipesHomeApp(
      entries: [
        RecipeEntry(name: 'Sample recipe', load: () async => _recipeApp()),
      ],
    ),
  );
  await tester.tap(find.text('Sample recipe'));
  await tester.pumpAndSettle();
  expect(find.text('Opened recipe'), findsOneWidget);
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('lists each recipe page by name from the default entry', (
    tester,
  ) async {
    // Tall enough for the whole list, which a lazy list builds on view only.
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RecipesHomeApp());

    for (final name in _recipeNames) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(recipeEntries.map((entry) => entry.name), _recipeNames);
  });

  group('opens the picked recipe by', () {
    Future<void> pick(
      WidgetTester tester,
      Future<void> Function() activate,
    ) async {
      final handle = tester.ensureSemantics();
      final loading = Completer<Widget>();
      await tester.pumpWidget(
        RecipesHomeApp(
          entries: [
            RecipeEntry(name: 'Slow recipe', load: () => loading.future),
          ],
        ),
      );

      await activate();
      await tester.pump();
      expect(find.text('Opened recipe'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Loading')), findsOneWidget);

      loading.complete(_recipeApp());
      await tester.pumpAndSettle();
      expect(find.text('Opened recipe'), findsOneWidget);
      handle.dispose();
    }

    testWidgets('tap after its loader completes', (tester) async {
      await pick(tester, () => tester.tap(find.text('Slow recipe')));
    });

    testWidgets('keyboard activation after its loader completes', (
      tester,
    ) async {
      await pick(tester, () async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      });
    });
  });

  testWidgets('runs a recipe from its own entry with no home page', (
    tester,
  ) async {
    final recipe = (await tester.runAsync(loadFocusDemo))!;

    await tester.pumpWidget(recipe);

    expect(find.byType(FocusDemoApp), findsOneWidget);
    expect(find.byType(RecipesHomeApp), findsNothing);
  });

  testWidgets('a recipe that fails to load shows an error naming it and '
      'leaves the list usable', (tester) async {
    var attempts = 0;
    final reported = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previous);
    await tester.pumpWidget(
      RecipesHomeApp(
        entries: [
          RecipeEntry(
            name: 'Broken recipe',
            load: () async {
              attempts++;
              throw StateError('no asset');
            },
          ),
        ],
      ),
    );

    await tester.tap(find.text('Broken recipe'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open Broken recipe.'), findsOneWidget);
    await tester.tap(find.text('Broken recipe'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(reported, hasLength(2));
  });

  testWidgets('back button of an opened recipe returns to the list', (
    tester,
  ) async {
    await _openRecipe(tester);
    expect(find.text('Sample recipe'), findsWidgets);

    await tester.tap(find.text('Back to recipes'));
    await tester.pumpAndSettle();

    expect(find.text('Opened recipe'), findsNothing);
    expect(find.text('Sample recipe'), findsOneWidget);
  });

  testWidgets('Escape from a focused control inside a recipe returns to the '
      'list', (tester) async {
    await _openRecipe(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Opened recipe'), findsNothing);
    expect(find.text('Sample recipe'), findsOneWidget);
  });

  testWidgets('back button has a semantic label and meets the target size', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _openRecipe(tester);

    expect(find.bySemanticsLabel('Back to recipes'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('every entry opens its own recipe app', (tester) async {
    expect(recipeEntries.map((entry) => entry.name), _recipeTypes.keys);
    for (final entry in recipeEntries) {
      final recipe = await tester.runAsync(entry.load);

      expect(recipe.runtimeType, _recipeTypes[entry.name], reason: entry.name);
    }
  });

  for (final name in [
    'Remote theme recipe',
    'Deep link recipe',
    'Multi-step form recipe',
  ]) {
    testWidgets(
      '$name disposes what its loader built when it leaves the tree',
      (tester) async {
        final entry = recipeEntries.singleWhere((entry) => entry.name == name);
        final recipe = (await tester.runAsync(entry.load))!;

        await tester.pumpWidget(recipe);
        await tester.pumpWidget(const SizedBox.shrink());

        expect(tester.takeException(), isNull);
      },
    );
  }

  group('the multi-step form, opened from the list,', () {
    late _HeldServer server;
    late GoRouter router;

    /// Opens the form on step 2, with step 1 answered and saved.
    Future<void> openForm(
      WidgetTester tester, {
      PersonalAnswers? personal,
    }) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final now = DateTime.utc(2026, 3);
      server = _HeldServer(now: () => now);
      final flow = MembershipFlow(
        device: DeviceDraftStore(now: () => now),
        server: server,
        now: () => now,
      );
      await flow.signIn('ann');
      flow.changeInterests(
        const InterestAnswers(topics: {'design'}, shirtSize: 'M'),
      );
      if (personal != null) flow.changePersonal(personal);
      await flow.saveNow();
      router = buildMembershipRouter(flow);
      await tester.pumpWidget(
        RecipesHomeApp(
          entries: [
            RecipeEntry(
              name: 'Form',
              load: () async => MembershipRecipeApp(
                router: router,
                flow: flow,
                server: server,
                ownsRouter: true,
              ),
            ),
          ],
        ),
      );
      await tester.tap(find.text('Form'));
      await pumpUntil(tester, find.byType(StratumLeftToggle));
      router.go(
        personal == null ? '/membership/personal' : '/membership/confirm',
      );
      await tester.pumpAndSettle();
    }

    /// What another tab of the same browser does to the shared device store.
    Future<void> signInElsewhere(String? accountId) =>
        DeviceDraftStore(now: () => DateTime.utc(2026, 3))
            .saveSignedInAccount(accountId);

    void resume(WidgetTester tester) => tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    Future<void> typeName(WidgetTester tester) async {
      await tester.enterText(
        find.widgetWithText(StratumTextInput, 'Full name'),
        'Ann Typed',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }

    final waysOut = <String, Future<void> Function(WidgetTester)>{
      'Back to recipes': (tester) => tester.tap(find.text('Back to recipes')),
      // From a button: a focused text field takes the key itself.
      'Escape': (tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      },
      'the system back button': (tester) => tester.binding.handlePopRoute(),
    };
    testWidgets('an answer to Start over never deletes the draft of an account '
        'signed in meanwhile', (tester) async {
      await openForm(tester);
      await server.saveDraft(
        ServerDraft(
          draftId: 'b1',
          accountId: 'bo',
          savedAt: DateTime.utc(2026, 3),
          answers: _personal,
        ),
      );
      router.go('/membership');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over'));
      await tester.pumpAndSettle();
      await signInElsewhere('bo');
      resume(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete and start over'));
      await tester.pumpAndSettle();

      expect(await server.readDraft(accountId: 'bo'), isNotNull);
    });

    testWidgets('closes during a send once another tab signed out', (
      tester,
    ) async {
      await openForm(tester, personal: _personal);
      await tester.enterText(
        find.widgetWithText(StratumTextInput, 'Account password'),
        'sample-secret',
      );
      final hold = server.hold = Completer<void>();
      await tester.tap(find.widgetWithText(StratumButton, 'Send application'));
      await tester.pump();
      await signInElsewhere(null);
      resume(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('Back to recipes'));
      await tester.pumpAndSettle();

      expect(find.byType(MembershipRecipeApp), findsNothing);
      hold.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets("asks on the browser's back, and shows no second list over "
        'the form', (tester) async {
      await openForm(tester);
      server.isOnline.value = false;
      await typeName(tester);
      Future<void> browserBack() async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/navigation',
          const JSONMethodCodec().encodeMethodCall(
            const MethodCall('pushRouteInformation', {
              'location': '/',
              'state': null,
            }),
          ),
          (_) {},
        );
        await tester.pumpAndSettle();
      }

      await browserBack();
      expect(find.byType(StratumAlertModal), findsOneWidget);
      expect(find.text('Stratum recipes'), findsNothing);
      await tester.tap(find.text('Stay'));
      await tester.pumpAndSettle();
      expect(find.text('Ann Typed'), findsOneWidget);

      await browserBack();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(find.text('Membership application'), findsOneWidget);
      expect(find.byType(MembershipRecipeApp), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final MapEntry(key: name, value: leave) in waysOut.entries) {
      testWidgets('asks once on $name with an answer not saved, and closes '
          'after Leave', (tester) async {
        await openForm(tester);
        server.isOnline.value = false;
        await typeName(tester);
        expect(find.text('Not saved'), findsOneWidget);

        await leave(tester);
        await tester.pumpAndSettle();
        expect(find.byType(StratumAlertModal), findsOneWidget);
        await tester.tap(find.text('Stay'));
        await tester.pumpAndSettle();
        expect(find.byType(StratumAlertModal), findsNothing);
        expect(find.text('Ann Typed'), findsOneWidget);
        await typeName(tester);

        await leave(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Leave'));
        await tester.pumpAndSettle();
        expect(find.byType(StratumAlertModal), findsNothing);
        expect(find.byType(MembershipRecipeApp), findsNothing);
        expect(find.text('Stratum recipes'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('stays on $name while a send runs, and says that it sends', (
        tester,
      ) async {
        await openForm(tester, personal: _personal);
        await tester.enterText(
          find.widgetWithText(StratumTextInput, 'Account password'),
          'sample-secret',
        );
        final hold = server.hold = Completer<void>();
        await tester.tap(
          find.widgetWithText(StratumButton, 'Send application'),
        );
        await tester.pump();

        await leave(tester);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.byType(MembershipRecipeApp), findsOneWidget);
        expect(find.text('Sending your application'), findsOneWidget);
        hold.complete();
        await tester.pumpAndSettle();
        expect(find.text('Your application was sent'), findsOneWidget);
        await leave(tester);
        await tester.pumpAndSettle();
        expect(find.byType(MembershipRecipeApp), findsNothing);
      });

      testWidgets('closes on $name with no alert once every answer is saved', (
        tester,
      ) async {
        await openForm(tester);
        await typeName(tester);
        expect(find.text('Saved'), findsOneWidget);

        await leave(tester);
        await tester.pumpAndSettle();

        expect(find.byType(StratumAlertModal), findsNothing);
        expect(find.byType(MembershipRecipeApp), findsNothing);
      });
    }
  });

  testWidgets('the back bar shows its label whole at 320 px wide and 200% '
      'text, with the recipe name giving way', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      RecipesHomeApp(
        entries: [
          RecipeEntry(
            name: 'A recipe with a rather long name',
            load: () async => _recipeApp(),
          ),
        ],
      ),
    );
    await tester.tap(find.text('A recipe with a rather long name'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final label = tester.getRect(find.text('Back to recipes'));
    expect(label.right, lessThanOrEqualTo(320));
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Back to recipes')).height,
      greaterThan(48),
    );
  });

  // A recipe is a nested app with its own focus scope, so Tab wraps inside it
  // and never reaches the bar's button; Escape (tested above) is the keyboard
  // path back to the list.
  testWidgets('Tab inside a recipe stays in the recipe, so Escape is the '
      'keyboard way back', (tester) async {
    await _openRecipe(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Opened recipe'), findsOneWidget);
  });
}
