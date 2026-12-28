import 'dart:async';
import 'dart:io';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart' show GoRouter;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_flow.dart';
import 'package:stratum_ui_example/membership/membership_recipe.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';

import '../support/pump_until.dart';

const _account = 'ann';
const _password = 'sample-secret';
const _saveDelay = Duration(milliseconds: 500);

const _interests = InterestAnswers(topics: {'design'}, shirtSize: 'M');
const _personal = PersonalAnswers(
  fullName: 'Ann Example',
  nationalId: '1234567890123',
  address: '1 Sample Road',
  phone: '0800000000',
);

/// A stand-in whose saves and sends wait for [hold], and which counts sends.
class _HeldServer extends MembershipServerStandIn {
  _HeldServer({required super.now});

  Completer<void>? hold;
  Completer<void>? holdRead;
  bool loseSubmitReply = false;
  int sends = 0;

  @override
  Future<ServerDraft?> readDraft({
    required String accountId,
    String? draftId,
  }) async {
    await holdRead?.future;
    return super.readDraft(accountId: accountId, draftId: draftId);
  }

  @override
  Future<void> saveDraft(ServerDraft draft) async {
    await hold?.future;
    await super.saveDraft(draft);
  }

  @override
  Future<void> submit({
    required String accountId,
    required String draftId,
    required InterestAnswers interests,
    required PersonalAnswers personal,
    required String password,
  }) async {
    sends++;
    await hold?.future;
    await super.submit(
      accountId: accountId,
      draftId: draftId,
      interests: interests,
      personal: personal,
      password: password,
    );
    if (loseSubmitReply) throw const ServerUnreachable();
  }
}

/// Device storage that can fail to forget the account.
base class _Storage extends InMemorySharedPreferencesAsync {
  _Storage() : super.empty();

  bool failsSignOut = false;

  @override
  Future<bool> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async {
    final keys = parameters.filter.allowList ?? const {};
    if (failsSignOut && keys.contains('membership_account')) {
      throw Exception('storage');
    }
    return super.clear(parameters, options);
  }
}

Finder _field(String label) => find.widgetWithText(StratumTextInput, label);

Finder _button(String label) => find.widgetWithText(StratumButton, label);

void main() {
  late _HeldServer server;
  late MembershipFlow flow;
  late GoRouter router;
  late _Storage storage;

  final now = DateTime.utc(2026, 3);

  setUp(() {
    storage = _Storage();
    SharedPreferencesAsyncPlatform.instance = storage;
  });

  MembershipFlow newFlow() => MembershipFlow(
    device: DeviceDraftStore(now: () => now),
    server: server,
    now: () => now,
  );

  /// Shows the app as a browser does at [location], on what the store holds.
  Future<void> start(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.defaultRouteNameTestValue = location;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    flow = newFlow();
    router = buildMembershipRouter(flow);
    await tester.pumpWidget(
      MembershipRecipeApp(
        key: UniqueKey(),
        router: router,
        flow: flow,
        server: server,
        ownsRouter: true,
      ),
    );
  }

  /// Shows the app at [location] and waits until its draft is read.
  Future<void> open(WidgetTester tester, String location) async {
    await start(tester, location);
    await pumpUntil(tester, find.byType(StratumLeftToggle));
    await tester.pumpAndSettle();
  }

  /// Keeps [interests] and [personal] as an earlier visit would have.
  Future<void> keepDraft({
    InterestAnswers interests = _interests,
    PersonalAnswers? personal = _personal,
  }) async {
    server = _HeldServer(now: () => now);
    final earlier = newFlow();
    await earlier.signIn(_account);
    earlier.changeInterests(interests);
    if (personal != null) earlier.changePersonal(personal);
    await earlier.saveNow();
    earlier.dispose();
  }

  Future<void> keepSignInOnly() async {
    server = _HeldServer(now: () => now);
    await DeviceDraftStore(now: () => now).saveSignedInAccount(_account);
  }

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(_field(label));
    await tester.enterText(_field(label), text);
    await tester.pump();
  }

  /// Starts over, past the question.
  Future<void> startOver(WidgetTester tester) async {
    await press(tester, _button('Start over'));
    await press(tester, _button('Delete and start over'));
  }

  String location() => router.routeInformationProvider.value.uri.toString();

  /// Moves the browser to [location] as its back button does.
  Future<void> browserBackTo(WidgetTester tester, String location) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {
          'location': location,
          'state': null,
        }),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  void resume(WidgetTester tester) => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

  Future<Map<String, Object?>> stored() => SharedPreferencesAsync().getAll();

  FocusNode focused() => FocusManager.instance.primaryFocus!;

  bool hasFocusIn(Finder finder) => find
      .descendant(
        of: finder,
        matching: find.byElementPredicate(
          (element) => element == focused().context,
        ),
        matchRoot: true,
      )
      .evaluate()
      .isNotEmpty;

  bool isTitleFocused(String title) =>
      focused() is! FocusScopeNode &&
      find
          .descendant(
            of: find.byElementPredicate(
              (element) => element == focused().context,
            ),
            matching: find.text(title),
          )
          .evaluate()
          .isNotEmpty;

  testWidgets('each step has its own address, and no address holds an answer', (
    tester,
  ) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/');
    await press(tester, _button('Sign in with a sample account'));
    await press(tester, _button('Open the application form'));

    expect(location(), '/membership/interests');
    await press(tester, find.text('Design'));
    await press(tester, find.text('M'));
    await press(tester, _button('Next'));
    expect(location(), '/membership/personal');
    await type(tester, 'Full name', _personal.fullName);
    await type(tester, 'National ID', _personal.nationalId);
    await press(tester, _button('Next'));
    expect(location(), '/membership/contact');
    await type(tester, 'Address', _personal.address);
    await type(tester, 'Phone number', _personal.phone);
    await press(tester, _button('Next'));
    expect(location(), '/membership/confirm');
    await type(tester, 'Account password', _password);
    await press(tester, _button('Send application'));

    expect(location(), '/');
    expect(find.text('Your application was sent'), findsOneWidget);
    expect(server.sends, 1);
  });

  testWidgets('a reload on a step opens it with the saved answers', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/personal');

    expect(location(), '/membership/personal');
    expect(find.text(_personal.fullName), findsOneWidget);
    expect(find.text(_personal.nationalId), findsOneWidget);
    expect(find.text('Step 2 of 4'), findsOneWidget);
  });

  testWidgets('an address past the first incomplete step opens that step', (
    tester,
  ) async {
    await keepDraft(personal: null);
    await open(tester, '/membership/confirm');

    expect(location(), '/membership/personal');
  });

  testWidgets('with no draft every step address opens step 1', (tester) async {
    await keepSignInOnly();
    await open(tester, '/membership/interests');
    for (final step in MembershipStep.values) {
      router.go('/membership/${step.name}');
      await tester.pumpAndSettle();

      expect(location(), '/membership/interests', reason: step.name);
    }
  });

  testWidgets('the membership address offers Continue and Start over with a '
      'draft, and opens step 1 with none', (tester) async {
    await keepDraft();
    await open(tester, '/membership');
    expect(location(), '/membership');
    expect(_button('Continue'), findsOneWidget);

    await startOver(tester);

    expect(location(), '/membership/interests');
    router.go('/membership');
    await tester.pumpAndSettle();
    expect(location(), '/membership/interests');
    expect(_button('Continue'), findsNothing);
  });

  testWidgets('Continue opens the first incomplete step', (tester) async {
    await keepDraft(
      personal: const PersonalAnswers(
        fullName: 'Ann Example',
        nationalId: '1234567890123',
        address: '',
        phone: '',
      ),
    );
    await open(tester, '/membership');

    await press(tester, _button('Continue'));

    expect(location(), '/membership/contact');
  });

  testWidgets('each save state shows its own words in a live region', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await keepDraft();
    await open(tester, '/membership/personal');
    void expectLive(String words) => expect(
      tester.getSemantics(find.text(words)),
      isSemantics(isLiveRegion: true),
      reason: words,
    );
    expectLive('Your answers are saved as you go');

    final hold = server.hold = Completer();
    await type(tester, 'Full name', 'Ann Changed');
    await tester.pump(_saveDelay);
    await tester.pump();
    expectLive('Saving');
    server.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    expectLive('Saved');

    server.isOnline.value = false;
    await type(tester, 'Full name', 'Ann Offline');
    await tester.pump(_saveDelay);
    // The alert is a live region only in the frame it appears in.
    expectLive('Not saved');
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('Retry beside Not saved saves again, and the page then says '
      'Saved', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    server.isOnline.value = false;
    await type(tester, 'Full name', 'Ann Offline');
    await tester.pump(_saveDelay);
    await tester.pumpAndSettle();
    server.isOnline.value = true;

    await press(tester, _button('Retry'));

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Ann Offline'), findsOneWidget);
    final draft = await server.readDraft(accountId: _account);
    expect(draft?.answers.fullName, 'Ann Offline');
  });

  testWidgets('Start over offline says the server part is not deleted yet, and '
      'Retry deletes it', (tester) async {
    await keepDraft();
    await open(tester, '/membership');
    server.isOnline.value = false;

    await startOver(tester);

    expect(find.text('Not deleted yet'), findsOneWidget);
    server.isOnline.value = true;
    expect(await server.readDraft(accountId: _account), isNotNull);
    await press(tester, _button('Retry'));
    expect(find.text('Not deleted yet'), findsNothing);
    expect(await server.readDraft(accountId: _account), isNull);
  });

  testWidgets('signing in offline stays on the start page and says so', (
    tester,
  ) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/');
    server.isOnline.value = false;

    await press(tester, _button('Sign in with a sample account'));

    expect(location(), '/');
    expect(find.text('You are not signed in'), findsOneWidget);
    server.isOnline.value = true;
    await press(tester, _button('Sign in with a sample account'));
    expect(find.text('You are not signed in'), findsNothing);
    expect(_button('Sign in with a sample account'), findsNothing);
    expect(_button('Sign out'), findsOneWidget);
  });

  testWidgets('Next on an empty step 1 focuses the first topic, and with a '
      'topic picked, the first shirt size', (tester) async {
    await keepSignInOnly();
    await open(tester, '/membership/interests');

    await press(tester, _button('Next'));

    expect(location(), '/membership/interests');
    expect(find.text('Choose at least one topic'), findsOneWidget);
    expect(hasFocusIn(find.byType(StratumLeftCheckbox).first), isTrue);

    await press(tester, find.text('Design'));
    expect(find.text('Choose at least one topic'), findsNothing);
    await press(tester, _button('Next'));

    expect(find.text('Choose a shirt size'), findsOneWidget);
    expect(hasFocusIn(find.byType(StratumLeftRadio<String>).first), isTrue);
  });

  testWidgets('Next on an empty step 2 focuses the full name', (tester) async {
    await keepDraft(personal: null);
    await open(tester, '/membership/personal');

    await press(tester, _button('Next'));

    expect(location(), '/membership/personal');
    expect(find.text('Enter your full name'), findsOneWidget);
    expect(hasFocusIn(_field('Full name')), isTrue);
  });

  testWidgets('after a failed save, leaving asks; after a good one, it does '
      'not', (tester) async {
    await keepDraft();
    await open(tester, '/membership/interests');
    server.isOnline.value = false;
    await press(tester, find.text('Business'));
    await tester.pump(_saveDelay);
    await tester.pumpAndSettle();

    await press(tester, _button('Back'));

    expect(find.byType(StratumAlertModal), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(location(), '/membership/interests');

    server.isOnline.value = true;
    await press(tester, _button('Back'));

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(location(), '/');
  });

  testWidgets('an answer typed and typed back leaves with no alert while the '
      'server is off', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    server.isOnline.value = false;
    await type(tester, 'Full name', 'Ann Offline');
    await type(tester, 'Full name', _personal.fullName);

    await press(tester, _button('Back'));
    expect(location(), '/membership/interests');
    await press(tester, _button('Back'));

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(location(), '/');
  });

  testWidgets('a save that does not end never keeps the EndUser from leaving', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/interests');
    final hold = server.hold = Completer();
    await tester.tap(find.text('Business'));
    await tester.pump();

    await tester.ensureVisible(_button('Back'));
    await tester.tap(_button('Back'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(location(), '/');
    hold.complete();
  });

  testWidgets('Next does nothing while Back waits for a slow save', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/interests');
    final hold = server.hold = Completer<void>();
    await tester.tap(find.text('Business'));
    await tester.pump();
    await tester.ensureVisible(_button('Back'));
    await tester.tap(_button('Back'));
    await tester.pump();

    await tester.tap(_button('Next'), warnIfMissed: false);
    await tester.pump();

    expect(location(), '/membership/interests');
    server.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    expect(location(), '/');
  });

  testWidgets('a second back press while the first waits for a slow save asks '
      'only once', (tester) async {
    await keepDraft();
    await open(tester, '/membership/interests');
    final hold = server.hold = Completer<void>();
    await tester.tap(find.text('Business'));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Stay'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(location(), '/membership/interests');
    server.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('an application sent in another tab ends the form with words of '
      'its own, and another one starts empty', (tester) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    final other = newFlow();
    await other.open();
    await other.submit(password: _password);
    other.dispose();
    await press(tester, _button('Back'));

    await type(tester, 'Address', '2 Sample Road');
    await tester.pump(_saveDelay);
    await tester.pumpAndSettle();

    expect(location(), '/');
    expect(
      find.text('This application was already sent or deleted'),
      findsOneWidget,
    );
    expect(find.text('Your application was sent'), findsNothing);
    await press(tester, _button('Start another application'));
    expect(location(), '/membership/interests');
    router.go('/');
    await tester.pumpAndSettle();
    expect(find.textContaining('already sent or deleted'), findsNothing);
  });

  testWidgets(
    'a send of a draft deleted in another tab says so, and never that '
    'it was sent',
    (tester) async {
      await keepDraft();
      await open(tester, '/membership/confirm');
      final other = newFlow();
      await other.open();
      await other.startOver();
      other.dispose();

      await type(tester, 'Account password', _password);
      await press(tester, _button('Send application'));

      expect(location(), '/');
      expect(
        find.text('This application was already sent or deleted'),
        findsOneWidget,
      );
      expect(find.text('Your application was sent'), findsNothing);
    },
  );

  testWidgets('a sign-in that finds an account signed in meanwhile shows that '
      'account, with no button left loading', (tester) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/');
    final hold = server.holdRead = Completer<void>();
    final first = flow.signIn(_account);
    await tester.tap(_button('Sign in with a sample account'));
    await tester.pump();

    server.holdRead = null;
    hold.complete();
    await first;
    await tester.pumpAndSettle();

    expect(_button('Sign in with a sample account'), findsNothing);
    expect(_button('Open the application form'), findsOneWidget);
  });

  testWidgets('the start page, signed out and in, and step 2 say that answers '
      'go to the server as they are typed', (tester) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/');
    final words = find.textContaining('on our server as you type');
    expect(words, findsOneWidget);
    await press(tester, _button('Sign in with a sample account'));
    expect(words, findsOneWidget);

    flow.changeInterests(_interests);
    router.go('/membership/personal');
    await tester.pumpAndSettle();

    expect(words, findsOneWidget);
  });

  testWidgets('going to the next step saves at once and does not ask', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    await type(tester, 'Full name', 'Ann Next');

    await tester.ensureVisible(_button('Next'));
    await tester.tap(_button('Next'));
    await tester.pump();

    final draft = await server.readDraft(accountId: _account);
    expect(draft?.answers.fullName, 'Ann Next');
    await tester.pumpAndSettle();
    expect(find.byType(StratumAlertModal), findsNothing);
    expect(location(), '/membership/contact');
  });

  testWidgets('the system back goes to the step before, and from step 1 to the '
      'start page', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(location(), '/membership/interests');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(location(), '/');
  });

  testWidgets('a browser back press from the flow asks through the leave check '
      'when a change is not saved', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    server.isOnline.value = false;
    await type(tester, 'Full name', 'Ann Offline');
    await tester.pump(_saveDelay);
    await tester.pumpAndSettle();

    await browserBackTo(tester, '/');

    expect(find.byType(StratumAlertModal), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(location(), '/membership/personal');
    expect(find.text('Ann Offline'), findsOneWidget);

    await browserBackTo(tester, '/');
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(location(), '/');
  });

  testWidgets(
    'the password is gone after a reload, and is in no stored value',
    (tester) async {
      await keepDraft();
      await open(tester, '/membership/confirm');
      await type(tester, 'Account password', _password);
      await tester.pump(_saveDelay);
      await tester.pumpAndSettle();
      expect((await stored()).toString(), isNot(contains(_password)));

      await open(tester, '/membership/confirm');

      expect(location(), '/membership/confirm');
      final password = tester.widget<EditableText>(
        find.descendant(
          of: _field('Account password'),
          matching: find.byType(EditableText),
        ),
      );
      expect(password.controller.text, isEmpty);
      expect(password.obscureText, isTrue);
    },
  );

  testWidgets('the send button is disabled while a send runs, and a failed '
      'send shows a retry', (tester) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    await type(tester, 'Account password', _password);
    final hold = server.hold = Completer();
    await tester.ensureVisible(_button('Send application'));
    await tester.tap(_button('Send application'));
    await tester.pump();

    await tester.tap(_button('Send application'), warnIfMissed: false);
    await tester.pump();
    expect(server.sends, 1);
    expect(find.byType(StratumSpinnerIndeterminate), findsWidgets);
    await tester.tap(_button('Back'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    router.go('/');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(location(), '/membership/confirm');
    await tester.enterText(_field('Account password'), 'other');
    expect(find.text('other'), findsNothing);
    // Enter on a keyboard, which no button blocks.
    tester
        .widget<EditableText>(
          find.descendant(
            of: _field('Account password'),
            matching: find.byType(EditableText),
          ),
        )
        .onSubmitted!(_password);

    server
      ..isOnline.value = false
      ..hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('We could not confirm that your application was sent'),
      findsOneWidget,
    );
    expect(server.sends, 1);
    server.isOnline.value = true;
    await press(tester, _button('Retry'));

    expect(server.sends, 2);
    expect(location(), '/');
    expect(find.text('Your application was sent'), findsOneWidget);
  });

  testWidgets('a send with no answer is said to be unconfirmed and safe to '
      'repeat, and a later change that ends the form names that send', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    server.loseSubmitReply = true;
    await type(tester, 'Account password', _password);
    await press(tester, _button('Send application'));
    expect(
      find.text('We could not confirm that your application was sent'),
      findsOneWidget,
    );
    expect(find.textContaining('It counts only once'), findsOneWidget);

    await press(tester, _button('Back'));
    await type(tester, 'Address', '2 Sample Road');
    await tester.pump(_saveDelay);
    await tester.pumpAndSettle();

    expect(location(), '/');
    expect(
      find.textContaining('an earlier send that got no answer'),
      findsOneWidget,
    );
  });

  testWidgets('after an accepted form, another application starts empty', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    await type(tester, 'Account password', _password);
    await press(tester, _button('Send application'));

    await press(tester, _button('Start another application'));

    expect(location(), '/membership/interests');
    router.go('/');
    await tester.pumpAndSettle();
    expect(find.text('Your application was sent'), findsNothing);
  });

  testWidgets('a signed-out EndUser goes to the start page', (tester) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/membership/contact');

    expect(location(), '/');
    expect(_button('Sign in with a sample account'), findsOneWidget);
  });

  testWidgets('a step whose saved answers cannot be read says so, and Retry '
      'opens it', (tester) async {
    await keepDraft();
    server.isOnline.value = false;
    await open(tester, '/membership/contact');

    expect(find.text('Your saved answers could not be read'), findsOneWidget);
    expect(find.byType(StratumTextInput), findsNothing);
    expect(_button('Next'), findsNothing);
    expect(location(), '/membership/contact');

    server.isOnline.value = true;
    await press(tester, _button('Retry'));

    expect(find.text('Your saved answers could not be read'), findsNothing);
    expect(location(), '/membership/contact');
    expect(find.text(_personal.address), findsOneWidget);
  });

  testWidgets('coming back into view follows a sign-out in another tab', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    await DeviceDraftStore(now: () => now).saveSignedInAccount(null);

    resume(tester);
    await tester.pumpAndSettle();

    expect(location(), '/');
    expect(_button('Sign in with a sample account'), findsOneWidget);
  });

  testWidgets('coming back into view with another account signed in shows none '
      'of the first one\'s answers', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    final fields = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((field) => field.controller)
        .toList();
    expect(fields.first.text, _personal.fullName);
    await DeviceDraftStore(now: () => now).saveSignedInAccount('bo');

    resume(tester);
    // Before a frame can take the page away.
    await tester.idle();
    for (final field in fields) {
      expect(field.text, isEmpty);
    }

    await tester.pumpAndSettle();
    expect(find.text(_personal.fullName), findsNothing);
    expect(flow.personal.fullName, isEmpty);
  });

  testWidgets('going out of view saves at once', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    await type(tester, 'Full name', 'Ann Hidden');

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.idle();

    expect(flow.saveStatus, DraftSaveStatus.saved);
    final draft = await server.readDraft(accountId: _account);
    expect(draft?.answers.fullName, 'Ann Hidden');
    resume(tester);
  });

  testWidgets('a new step puts focus on its title, and the title is a header', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await keepDraft();
    await open(tester, '/membership/interests');

    await press(tester, _button('Next'));

    expect(
      tester.getSemantics(find.text('About you')),
      isSemantics(isHeader: true, isFocused: true),
    );
    handle.dispose();
  });

  testWidgets('every step fits at twice the text size', (tester) async {
    await keepDraft();
    await open(tester, '/membership/interests');
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final place in ['', ...MembershipStep.values.map((it) => it.name)]) {
      router.go('/membership/$place');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: place);
    }
    // The keyboard of a phone on its side leaves less room than the title.
    tester.view.physicalSize = const Size(640, 360);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    router.go('/');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the setup list names the server, the sign-in, the leave check, '
      'and the window lines of macOS and Linux', (tester) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/');

    for (final text in [
      'membership_server_stand_in.dart',
      'MembershipFlow.signIn',
      'onExit: (context, state) => flow.unsavedChanges.confirmLeave()',
      'windowShouldClose',
      'StratumCloseQuestionAsked',
      'MainFlutterWindow.swift',
      'gtk_window_list_toplevels',
      'my_application.cc',
      'MembershipFlow.signOut',
      'another provider',
      'Sign out button',
      'privacy notice',
    ]) {
      expect(find.textContaining(text), findsWidgets, reason: text);
    }
  });

  testWidgets("the stand-in's page says it takes sample data only", (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/');
    for (final place in ['/', '/membership', '/membership/personal']) {
      router.go(place);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Enter sample data only'),
        findsOneWidget,
        reason: place,
      );
      expect(find.byType(StratumLeftToggle), findsOneWidget, reason: place);
    }
  });

  /// Fails when the last typed text is still kept for the browser's autofill:
  /// it is only dropped once no field holds the keyboard.
  void expectTypedTextForgotten(WidgetTester tester) {
    final calls = tester.testTextInput.log;
    final forgotten = calls.lastIndexWhere(
      (call) =>
          call.method == 'TextInput.finishAutofillContext' &&
          call.arguments == false,
    );
    final typed = calls.lastIndexWhere(
      (call) =>
          call.method == 'TextInput.setClient' ||
          call.method == 'TextInput.clearClient',
    );
    expect(typed, isNonNegative);
    expect(forgotten, greaterThan(typed));
  }

  testWidgets('says in words that the answers are read, at the start', (
    tester,
  ) async {
    await keepDraft();
    final hold = server.holdRead = Completer<void>();
    await start(tester, '/membership/personal');

    await pumpUntil(tester, find.text('Reading your saved answers'));

    server.holdRead = null;
    hold.complete();
    await pumpUntil(tester, find.text(_personal.fullName));
    await tester.pumpAndSettle();
    expect(find.text('Reading your saved answers'), findsNothing);
  });

  testWidgets('a retry says that it reads, never that it could not, until it '
      'fails again', (tester) async {
    await keepDraft();
    server.isOnline.value = false;
    await open(tester, '/membership/contact');
    final hold = server.holdRead = Completer<void>();

    await tester.tap(_button('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Reading your saved answers'), findsOneWidget);
    expect(find.text('Your saved answers could not be read'), findsNothing);
    server.holdRead = null;
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text('Your saved answers could not be read'), findsOneWidget);
    expect(isTitleFocused('Contact'), isTrue);
  });

  testWidgets(
    'Start over asks first, and keeping the answers changes nothing',
    (tester) async {
      await keepDraft();
      await open(tester, '/membership');

      await press(tester, _button('Start over'));

      expect(find.byType(StratumAlertModal), findsOneWidget);
      expect(find.textContaining('cannot come back'), findsOneWidget);
      expect(hasFocusIn(_button('Keep my answers')), isTrue);
      await press(tester, _button('Keep my answers'));
      expect(location(), '/membership');
      expect(flow.personal.fullName, _personal.fullName);
      expect(await server.readDraft(accountId: _account), isNotNull);
    },
  );

  testWidgets('what the EndUser typed is dropped from the page after an '
      'accepted form', (tester) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    await type(tester, 'Account password', _password);

    await press(tester, _button('Send application'));

    expectTypedTextForgotten(tester);
  });

  testWidgets('what the EndUser typed is dropped from the page after a '
      'sign-out', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    await type(tester, 'Full name', 'Ann Typed');
    await tester.pump(_saveDelay);
    router.go('/');
    await tester.pumpAndSettle();

    await press(tester, _button('Sign out'));

    expectTypedTextForgotten(tester);
  });

  testWidgets('what the EndUser typed is dropped from the page after Start '
      'over', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    await type(tester, 'Full name', 'Ann Typed');
    await tester.pump(_saveDelay);
    router.go('/membership');
    await tester.pumpAndSettle();

    await startOver(tester);

    expectTypedTextForgotten(tester);
  });

  testWidgets('the national ID is not offered to autofill', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');

    List<String>? hintsOf(String label) => tester
        .widget<EditableText>(
          find.descendant(
            of: _field(label),
            matching: find.byType(EditableText),
          ),
        )
        .autofillHints
        ?.toList();

    expect(hintsOf('National ID'), isNull);
    expect(hintsOf('Full name'), [AutofillHints.name]);
  });

  testWidgets('a refused password says so, clears the field, and focuses it', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    await type(tester, 'Account password', 'wrong-password');

    await press(tester, _button('Send application'));

    expect(find.text('This password is not right. Enter it again.'), findsOne);
    expect(
      find.text('We could not confirm that your application was sent'),
      findsNothing,
    );
    expect(location(), '/membership/confirm');
    expect(hasFocusIn(_field('Account password')), isTrue);
    final field = tester.widget<EditableText>(
      find.descendant(
        of: _field('Account password'),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, isEmpty);

    await type(tester, 'Account password', _password);
    expect(find.textContaining('is not right'), findsNothing);
    await press(tester, _button('Send application'));
    expect(location(), '/');
  });

  testWidgets('a sign-out the device cannot store says so, and Retry signs '
      'out', (tester) async {
    await keepDraft();
    await open(tester, '/');
    storage.failsSignOut = true;

    await press(tester, _button('Sign out'));

    expect(find.text('You are still signed in on this device'), findsOneWidget);
    storage.failsSignOut = false;
    await press(tester, _button('Retry'));
    expect(find.text('You are still signed in on this device'), findsNothing);
    final device = DeviceDraftStore(now: () => now);
    expect(await device.readSignedInAccount(), isNull);
  });

  testWidgets('a sign-out in another tab during a send never says to the next '
      'EndUser that a form was sent', (tester) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    await type(tester, 'Account password', _password);
    final hold = server.hold = Completer<void>();
    await tester.ensureVisible(_button('Send application'));
    await tester.tap(_button('Send application'));
    await tester.pump();
    await tester.pump();
    expect(server.sends, 1);
    await DeviceDraftStore(now: () => now).saveSignedInAccount(null);

    resume(tester);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(location(), '/');
    server.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    await press(tester, _button('Sign in with a sample account'));

    expect(find.text('Your application was sent'), findsNothing);
    await press(tester, _button('Open the application form'));
    expect(location(), '/membership/interests');
  });

  testWidgets(
    'focus goes to the main button after a Retry of a save or a send',
    (tester) async {
      await keepDraft();
      await open(tester, '/membership/contact');
      server.isOnline.value = false;
      await type(tester, 'Address', '2 Sample Road');
      await tester.pump(_saveDelay);
      await tester.pumpAndSettle();
      await press(tester, _button('Retry'));
      expect(hasFocusIn(_button('Next')), isTrue);

      await press(tester, _button('Next'));
      await type(tester, 'Account password', _password);
      await press(tester, _button('Send application'));
      await press(tester, _button('Retry').last);
      expect(
        find.text('We could not confirm that your application was sent'),
        findsOneWidget,
      );
      expect(hasFocusIn(_button('Send application')), isTrue);
    },
  );

  testWidgets('coming back to the start page puts focus on its title', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/');
    await press(tester, _button('Open the application form'));

    await press(tester, _button('Back'));

    expect(location(), '/');
    expect(isTitleFocused('Membership application'), isTrue);
  });

  testWidgets('the last step says that it sends, and never says Saved under '
      'the password', (tester) async {
    await keepDraft();
    await open(tester, '/membership/contact');
    await type(tester, 'Address', '2 Sample Road');
    await press(tester, _button('Next'));
    expect(location(), '/membership/confirm');
    expect(flow.saveStatus, DraftSaveStatus.saved);
    expect(find.text('Saved'), findsNothing);

    await type(tester, 'Account password', _password);
    final hold = server.hold = Completer<void>();
    await tester.ensureVisible(_button('Send application'));
    await tester.tap(_button('Send application'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Sending your application'), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('Back shows that it waits for a slow save', (tester) async {
    await keepDraft();
    await open(tester, '/membership/interests');
    final hold = server.hold = Completer<void>();
    await tester.tap(find.text('Business'));
    await tester.pump();

    await tester.ensureVisible(_button('Back'));
    await tester.tap(_button('Back'));
    await tester.pump();

    expect(tester.widget<StratumButton>(_button('Back')).loading, isTrue);
    server.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    expect(location(), '/');
  });

  testWidgets('a field with an error keeps its label in view at twice the text '
      'size', (tester) async {
    await keepDraft(personal: null);
    await open(tester, '/membership/personal');
    tester.view.physicalSize = const Size(360, 420);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await type(tester, 'Full name', 'Ann');

    await press(tester, _button('Next'));

    expect(find.text('Enter the 13 digits of your national ID'), findsOne);
    final scroll = tester.getRect(
      find
          .ancestor(
            of: _field('National ID'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      tester.getRect(find.text('National ID')).top,
      greaterThanOrEqualTo(scroll.top),
    );
  });

  testWidgets('the runner lines the setup list shows are the ones the example '
      'runs', (tester) async {
    server = _HeldServer(now: () => now);
    await open(tester, '/');
    final shown = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .map((code) => code.data!)
        .toList();

    for (final (path, mark) in [
      ('macos/Runner/MainFlutterWindow.swift', 'class MainFlutterWindow'),
      ('linux/runner/my_application.cc', 'my_application_shutdown'),
    ]) {
      final runner = File(path).readAsLinesSync().toSet();
      final lines = shown
          .singleWhere((code) => code.contains(mark))
          .split('\n')
          .where((line) => !line.contains('... the standard lines ...'))
          .toSet();
      expect(runner, containsAll(lines), reason: path);
    }
  });

  /// Presses [finder] with the keyboard, after another control had the focus.
  Future<void> pressByKey(WidgetTester tester, Finder finder) async {
    for (final control in [find.byType(StratumLeftToggle), finder]) {
      await tester.ensureVisible(control);
      Focus.of(
        tester.element(
          find.descendant(of: control, matching: find.byType(Text)).first,
        ),
      ).requestFocus();
      await tester.pump();
      expect(hasFocusIn(control), isTrue);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
  }

  testWidgets('focus goes to the title after the Retry of a delete', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership');
    server.isOnline.value = false;
    await startOver(tester);
    server.isOnline.value = true;

    await pressByKey(tester, _button('Retry'));

    expect(find.text('Not deleted yet'), findsNothing);
    expect(isTitleFocused('Interests'), isTrue);
  });

  testWidgets('focus goes to the title after the Retry of a sign-out', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/');
    storage.failsSignOut = true;
    await press(tester, _button('Sign out'));
    storage.failsSignOut = false;

    await pressByKey(tester, _button('Retry'));

    expect(_button('Retry'), findsNothing);
    expect(isTitleFocused('Membership application'), isTrue);
  });

  testWidgets('an account another tab signed in is read, and no sign-in is '
      'offered, while an earlier save hangs', (tester) async {
    await keepDraft();
    await open(tester, '/membership/personal');
    final hold = server.hold = Completer<void>();
    await type(tester, 'Full name', 'Ann Slow');
    await tester.pump(_saveDelay);
    await DeviceDraftStore(now: () => now).saveSignedInAccount('bo');

    resume(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The left page's exit starts only now; the spinner never settles.
    await tester.pump(const Duration(seconds: 1));

    expect(location(), '/');
    expect(_button('Sign in with a sample account'), findsNothing);
    expect(find.text('Reading your saved answers'), findsOneWidget);
    server.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    expect(flow.accountId, 'bo');
    expect(_button('Open the application form'), findsOneWidget);
  });

  testWidgets('a password left with Back is dropped from the page', (
    tester,
  ) async {
    await keepDraft();
    await open(tester, '/membership/confirm');
    await type(tester, 'Account password', _password);

    await press(tester, _button('Back'));

    expect(location(), '/membership/contact');
    expectTypedTextForgotten(tester);
  });
}
