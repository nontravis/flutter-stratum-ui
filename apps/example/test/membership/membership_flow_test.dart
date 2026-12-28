import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_flow.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';

const _deviceKey = 'membership_draft';
const _marksKey = 'membership_discarded_drafts';
const _serverKey = 'membership_server_stand_in';
const _delay = Duration(milliseconds: 500);
const _password = 'sample-secret';

const _interests = InterestAnswers(topics: {'design'}, shirtSize: 'M');
const _personal = PersonalAnswers(
  fullName: 'Ann Example',
  nationalId: '1234567890123',
  address: '1 Sample Road',
  phone: '0800000000',
);

PersonalAnswers _named(String fullName) => PersonalAnswers(
  fullName: fullName,
  nationalId: _personal.nationalId,
  address: _personal.address,
  phone: _personal.phone,
);

DeviceDraft _stepOne(String accountId) => DeviceDraft(
  draftId: 'device-only',
  accountId: accountId,
  savedAt: DateTime.utc(2026, 3),
  interests: _interests,
);

/// A stand-in whose replies wait for [hold], and which counts what it got.
class _HeldServer extends MembershipServerStandIn {
  _HeldServer({required super.now});

  Completer<void>? hold;
  Completer<void>? holdRead;
  Completer<void>? holdDelete;
  bool loseSaveReply = false;
  bool loseSubmitReply = false;
  bool failDelete = false;
  ServerDraft? wrongDraft;
  int saves = 0;
  final List<String> submitted = [];

  @override
  Future<ServerDraft?> readDraft({
    required String accountId,
    String? draftId,
  }) async {
    await holdRead?.future;
    if (wrongDraft != null) return wrongDraft;
    return super.readDraft(accountId: accountId, draftId: draftId);
  }

  @override
  Future<void> deleteDraft({
    required String accountId,
    required String draftId,
  }) async {
    await holdDelete?.future;
    if (failDelete) throw const ServerUnreachable();
    await super.deleteDraft(accountId: accountId, draftId: draftId);
  }

  @override
  Future<void> saveDraft(ServerDraft draft) async {
    saves++;
    await hold?.future;
    await super.saveDraft(draft);
    if (loseSaveReply) {
      loseSaveReply = false;
      throw const ServerUnreachable();
    }
  }

  @override
  Future<void> submit({
    required String accountId,
    required String draftId,
    required InterestAnswers interests,
    required PersonalAnswers personal,
    required String password,
  }) async {
    submitted.add(draftId);
    await hold?.future;
    await super.submit(
      accountId: accountId,
      draftId: draftId,
      interests: interests,
      personal: personal,
      password: password,
    );
    if (loseSubmitReply) {
      loseSubmitReply = false;
      throw const ServerUnreachable();
    }
  }
}

/// Device storage that can fail one kind of change.
base class _Storage extends InMemorySharedPreferencesAsync {
  _Storage() : super.empty();

  bool failsMark = false;
  bool failsDraftDelete = false;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (failsMark && key == _marksKey) throw Exception('storage');
    return super.setString(key, value, options);
  }

  @override
  Future<bool> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async {
    final keys = parameters.filter.allowList ?? const {};
    if (failsDraftDelete && keys.contains(_deviceKey)) {
      throw Exception('storage');
    }
    return super.clear(parameters, options);
  }
}

void main() {
  late DateTime now;
  late _HeldServer server;
  late _Storage storage;

  setUp(() {
    storage = _Storage();
    SharedPreferencesAsyncPlatform.instance = storage;
    now = DateTime.utc(2026, 3);
  });

  // Made inside the test body, so their futures run on the test's clock.
  MembershipFlow newFlow() {
    final flow = MembershipFlow(
      device: DeviceDraftStore(now: () => now),
      server: server,
      now: () => now,
    );
    addTearDown(flow.dispose);
    return flow;
  }

  Future<MembershipFlow> signedIn() async {
    server = _HeldServer(now: () => now);
    final flow = newFlow();
    await flow.signIn('ann');
    return flow;
  }

  Future<MembershipFlow> saved() async {
    final flow = await signedIn();
    flow
      ..changeInterests(_interests)
      ..changePersonal(_personal);
    await flow.saveNow();
    return flow;
  }

  Future<Map<String, Object?>?> deviceDraft() async {
    final stored = await SharedPreferencesAsync().getString(_deviceKey);
    return stored == null ? null : jsonDecode(stored) as Map<String, Object?>;
  }

  /// What another tab of the same browser does to the shared device store.
  Future<void> signInElsewhere(String? accountId) =>
      DeviceDraftStore(now: () => now).saveSignedInAccount(accountId);

  Future<ServerDraft?> serverDraft([String accountId = 'ann']) =>
      server.readDraft(accountId: accountId);

  Future<void> expectNoDrafts() async {
    expect(await deviceDraft(), isNull);
    expect(await serverDraft(), isNull);
  }

  testWidgets('nothing is saved 499 ms after the last key, and one save runs '
      'at 500 ms', (tester) async {
    final flow = await signedIn();

    flow.changePersonal(_named('A'));
    await tester.pump(const Duration(milliseconds: 300));
    flow.changePersonal(_named('An'));
    await tester.pump(const Duration(milliseconds: 499));
    expect(server.saves, 0);
    expect(await deviceDraft(), isNull);

    await tester.pump(const Duration(milliseconds: 1));

    expect(server.saves, 1);
    expect((await serverDraft())?.answers.fullName, 'An');
  });

  testWidgets('saveNow saves at once and drops the waiting save', (
    tester,
  ) async {
    final flow = await signedIn();
    flow.changePersonal(_personal);

    await flow.saveNow();
    expect(server.saves, 1);
    await tester.pump(_delay);

    expect(server.saves, 1);
  });

  testWidgets('a change during a save is saved after it, and the newest '
      'answers stay', (tester) async {
    final flow = await signedIn();
    server.hold = Completer();
    flow.changePersonal(_named('First'));
    await tester.pump(_delay);

    flow.changePersonal(_named('Second'));
    await tester.pump(_delay);
    expect(server.saves, 1);
    server.hold!.complete();
    await tester.pump();

    expect(server.saves, 2);
    expect((await serverDraft())?.answers.fullName, 'Second');
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('saves asked for while one hangs wait as one, so a send waits '
      'two deadlines at most before it goes out', (tester) async {
    final flow = await saved();
    server.hold = Completer();
    for (final name in ['A', 'An', 'Ann', 'Anne']) {
      flow.changePersonal(_named(name));
      await tester.pump(_delay);
    }
    Object? error;
    unawaited(
      flow.submit(password: _password).then((_) {}, onError: (e) => error = e),
    );
    await tester.pump(serverDeadline * 3);

    expect(server.saves, 3);
    expect(server.submitted, hasLength(1));
    expect(error, isA<ServerUnreachable>());
  });

  testWidgets('a change after Start over is saved, although a save asked for '
      'before it still waits', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    flow.changePersonal(_named('Running'));
    await tester.pump(_delay);
    flow.changePersonal(_named('Waiting'));
    await tester.pump(_delay);

    unawaited(flow.startOver());
    flow.changePersonal(_named('New'));
    final saving = flow.saveNow();
    server.hold = null;
    hold.complete();
    await saving;

    expect((await serverDraft())?.answers.fullName, 'New');
  });

  testWidgets('answers cleared after a save with a lost reply are cleared on '
      'the server too', (tester) async {
    final flow = await signedIn();
    server.loseSaveReply = true;
    flow.changePersonal(_personal);
    await flow.saveNow();
    expect(flow.saveStatus, DraftSaveStatus.failed);

    flow.changePersonal(
      const PersonalAnswers(
        fullName: '',
        nationalId: '',
        address: '',
        phone: '',
      ),
    );
    await flow.saveNow();

    expect(flow.saveStatus, DraftSaveStatus.saved);
    final kept = (await serverDraft())?.answers;
    expect(kept?.fullName, isEmpty);
    expect(kept?.nationalId, isEmpty);
  });

  testWidgets('the status goes saving, then saved', (tester) async {
    final flow = await signedIn();
    final statuses = <DraftSaveStatus>[];
    flow.addListener(() => statuses.add(flow.saveStatus));
    server.hold = Completer();
    flow.changePersonal(_personal);
    expect(flow.saveStatus, DraftSaveStatus.idle);

    await tester.pump(_delay);
    expect(flow.saveStatus, DraftSaveStatus.saving);
    server.hold!.complete();
    await tester.pump();

    expect(flow.saveStatus, DraftSaveStatus.saved);
    expect(statuses.toSet(), {
      DraftSaveStatus.idle,
      DraftSaveStatus.saving,
      DraftSaveStatus.saved,
    });
  });

  testWidgets('offline it goes failed, keeps the answers, and the next change '
      'saves again', (tester) async {
    final flow = await signedIn();
    server.isOnline.value = false;
    flow
      ..changeInterests(_interests)
      ..changePersonal(_named('Offline'));
    await tester.pump(_delay);

    expect(flow.saveStatus, DraftSaveStatus.failed);
    expect(flow.personal.fullName, 'Offline');
    expect((await deviceDraft())?['topics'], ['design']);

    server.isOnline.value = true;
    flow.changePersonal(_named('Online'));
    await tester.pump(_delay);

    expect(flow.saveStatus, DraftSaveStatus.saved);
    expect((await serverDraft())?.answers.fullName, 'Online');
  });

  testWidgets('unsaved holds from the change until its save ends, and again '
      'after a failure', (tester) async {
    final flow = await signedIn();
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    server.hold = Completer();

    flow.changePersonal(_personal);
    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
    await tester.pump(_delay);
    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
    server.hold!.complete();
    await tester.pump();
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);

    server.isOnline.value = false;
    flow.changePersonal(_named('Offline'));
    await tester.pump(_delay);

    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
  });

  testWidgets('each answer is unsaved while it differs from the saved one, and '
      'typed back in time starts no save', (tester) async {
    final flow = await saved();
    PersonalAnswers personal({
      String? fullName,
      String? nationalId,
      String? address,
      String? phone,
    }) => PersonalAnswers(
      fullName: fullName ?? _personal.fullName,
      nationalId: nationalId ?? _personal.nationalId,
      address: address ?? _personal.address,
      phone: phone ?? _personal.phone,
    );
    final changes = <String, void Function()>{
      'topics': () => flow.changeInterests(
        const InterestAnswers(topics: {'design', 'business'}, shirtSize: 'M'),
      ),
      'shirt size': () => flow.changeInterests(
        const InterestAnswers(topics: {'design'}, shirtSize: 'L'),
      ),
      'full name': () => flow.changePersonal(personal(fullName: 'Other')),
      'national ID': () => flow.changePersonal(personal(nationalId: '1')),
      'address': () => flow.changePersonal(personal(address: 'Other')),
      'phone': () => flow.changePersonal(personal(phone: '1')),
    };

    for (final MapEntry(key: name, value: change) in changes.entries) {
      change();
      expect(flow.unsavedChanges.hasUnsavedChanges, isTrue, reason: name);
      flow
        ..changeInterests(_interests)
        ..changePersonal(personal());
      expect(flow.unsavedChanges.hasUnsavedChanges, isFalse, reason: name);
    }
    await tester.pump(_delay);

    expect(server.saves, 1);
    expect(flow.saveStatus, DraftSaveStatus.saved);
  });

  testWidgets('the same topics picked in another order are no change', (
    tester,
  ) async {
    final flow = await signedIn();
    flow.changeInterests(
      const InterestAnswers(topics: {'design', 'business'}, shirtSize: 'M'),
    );
    await flow.saveNow();

    flow.changeInterests(
      const InterestAnswers(topics: {'business', 'design'}, shirtSize: 'M'),
    );

    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('after a save with a lost reply, the older answers typed back '
      'are unsaved until a save succeeds', (tester) async {
    final flow = await saved();
    server.loseSaveReply = true;
    flow.changePersonal(_named('Lost reply'));
    await flow.saveNow();
    expect((await serverDraft())?.answers.fullName, 'Lost reply');

    flow.changePersonal(_personal);
    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
    await tester.pump(_delay);

    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    expect(flow.saveStatus, DraftSaveStatus.saved);
    expect((await serverDraft())?.answers.fullName, _personal.fullName);

    flow
      ..changePersonal(_named('Typed'))
      ..changePersonal(_personal);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('the older answers typed back while a save runs are saved after '
      'it', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    flow.changePersonal(_named('Running'));
    await tester.pump(_delay);

    flow.changePersonal(_personal);
    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
    hold.complete();
    await tester.pump(_delay);

    expect((await serverDraft())?.answers.fullName, _personal.fullName);
    expect(server.saves, 3);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    flow
      ..changePersonal(_named('Typed'))
      ..changePersonal(_personal);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('answers typed back to what a running save writes are not saved '
      'twice', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    flow.changePersonal(_named('Running'));
    await tester.pump(_delay);

    flow
      ..changePersonal(_named('Typed'))
      ..changePersonal(_named('Running'));
    hold.complete();
    await tester.pump(_delay);

    expect(server.saves, 2);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    expect(flow.saveStatus, DraftSaveStatus.saved);
  });

  testWidgets('answers typed back to the restored ones are no change', (
    tester,
  ) async {
    await saved();
    final flow = newFlow();
    await flow.open();

    flow
      ..changeInterests(
        const InterestAnswers(topics: {'business'}, shirtSize: 'L'),
      )
      ..changePersonal(_named('Typed'));
    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
    flow
      ..changeInterests(_interests)
      ..changePersonal(_personal);

    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('after Start over, answers typed and cleared are no change and '
      'make no draft', (tester) async {
    final flow = await saved();
    await flow.startOver();

    flow.changePersonal(_named('Typed'));
    expect(flow.unsavedChanges.hasUnsavedChanges, isTrue);
    flow.changePersonal(
      const PersonalAnswers(
        fullName: '',
        nationalId: '',
        address: '',
        phone: '',
      ),
    );
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    await tester.pump(_delay);

    expect(flow.saveStatus, DraftSaveStatus.idle);
    await expectNoDrafts();
  });

  testWidgets('the password never makes changes unsaved', (tester) async {
    final flow = await saved();
    server.isOnline.value = false;

    await expectLater(
      flow.submit(password: _password),
      throwsA(isA<ServerUnreachable>()),
    );

    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    final preferences = SharedPreferencesAsync();
    for (final key in await preferences.getKeys()) {
      expect(await preferences.getString(key), isNot(contains(_password)));
    }
  });

  testWidgets('step 1 answers go to the device, and step 2 and 3 answers to '
      'the server alone', (tester) async {
    final flow = await signedIn();
    flow.changeInterests(_interests);
    await flow.saveNow();
    expect(server.saves, 0);
    expect((await deviceDraft())?['topics'], ['design']);

    flow.changePersonal(_personal);
    await flow.saveNow();

    final device = jsonEncode(await deviceDraft());
    expect(device, isNot(contains(_personal.fullName)));
    expect(device, isNot(contains(_personal.nationalId)));
    expect(device, isNot(contains(_personal.address)));
    expect(device, isNot(contains(_personal.phone)));
    final sent = await serverDraft();
    expect(sent?.answers.address, _personal.address);
    final stored = await SharedPreferencesAsync().getString(_serverKey);
    expect(stored, isNot(contains('design')));
  });

  testWidgets('answers the EndUser cleared are cleared on the server too', (
    tester,
  ) async {
    final flow = await saved();

    flow.changePersonal(
      const PersonalAnswers(
        fullName: '',
        nationalId: '',
        address: '',
        phone: '',
      ),
    );
    await flow.saveNow();

    expect((await serverDraft())?.answers.fullName, isEmpty);
  });

  testWidgets(
    'the first incomplete step is found again from restored answers',
    (tester) async {
      final flow = await signedIn();
      expect(flow.firstIncompleteStep, MembershipStep.interests);
      flow
        ..changeInterests(_interests)
        ..changePersonal(
          const PersonalAnswers(
            fullName: 'Ann Example',
            nationalId: '123456789012',
            address: '1 Sample Road',
            phone: '0800000000',
          ),
        );
      await flow.saveNow();

      final restored = newFlow();
      await restored.open();

      expect(restored.firstIncompleteStep, MembershipStep.personal);
      restored.changePersonal(
        const PersonalAnswers(
          fullName: 'Ann Example',
          nationalId: '1234567890123',
          address: '',
          phone: '',
        ),
      );
      expect(restored.firstIncompleteStep, MembershipStep.contact);
      restored.changePersonal(_personal);
      expect(restored.firstIncompleteStep, MembershipStep.confirm);
    },
  );

  testWidgets('a new flow on the same device opens with the saved answers', (
    tester,
  ) async {
    await saved();

    final flow = newFlow();
    await flow.open();

    expect(flow.accountId, 'ann');
    expect(flow.hasDraft, isTrue);
    expect(flow.interests.topics, {'design'});
    expect(flow.interests.shirtSize, 'M');
    expect(flow.personal.fullName, _personal.fullName);
    expect(flow.personal.phone, _personal.phone);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('a flow opened offline takes no answer, and opening again '
      'restores', (tester) async {
    await saved();
    final draftId = (await deviceDraft())?['draftId'];
    server.isOnline.value = false;
    final flow = newFlow();
    await flow.open();

    expect(flow.accountId, 'ann');
    expect(flow.isLoaded, isFalse);
    flow
      ..changeInterests(const InterestAnswers(topics: {}, shirtSize: 'L'))
      ..changePersonal(_named('New Name'));
    await flow.saveNow();
    await flow.startOver();
    await expectLater(
      flow.submit(password: _password),
      throwsA(isA<StateError>()),
    );
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    expect(flow.personal.fullName, isEmpty);
    expect((await deviceDraft())?['shirtSize'], 'M');
    server.isOnline.value = true;
    expect((await serverDraft())?.answers.fullName, _personal.fullName);

    await flow.open();

    expect(flow.isLoaded, isTrue);
    expect(flow.interests.shirtSize, 'M');
    expect(flow.personal.address, _personal.address);
    expect((await deviceDraft())?['draftId'], draftId);
  });

  testWidgets('opening a loaded flow again keeps the answers not saved yet', (
    tester,
  ) async {
    final flow = await saved();
    flow.changePersonal(_named('Typed'));

    await flow.open();

    expect(flow.personal.fullName, 'Typed');
  });

  testWidgets("the device's draft id wins when the server holds it too", (
    tester,
  ) async {
    await saved();
    final draftId = (await deviceDraft())?['draftId'];
    await server.saveDraft(
      ServerDraft(
        draftId: 'newer',
        accountId: 'ann',
        savedAt: now.add(const Duration(minutes: 1)),
        answers: _named('Newer'),
      ),
    );

    final flow = newFlow();
    await flow.open();
    await flow.submit(password: _password);

    expect(server.submitted, [draftId]);
  });

  testWidgets("the server's newest draft is taken, with the device's step 1 "
      "answers, when the server lacks the device's id", (tester) async {
    await saved();
    final draftId = (await serverDraft())?.draftId;
    await DeviceDraftStore(now: () => now).write(_stepOne('ann'));

    final flow = newFlow();
    await flow.open();

    expect(flow.interests.shirtSize, 'M');
    expect(flow.personal.fullName, _personal.fullName);
    await flow.submit(password: _password);
    expect(server.submitted, [draftId]);
  });

  final restores = <String, Future<void> Function(MembershipFlow)>{
    'opens': (flow) => flow.open(),
    'signs in': (flow) => flow.signIn('ann'),
  };
  for (final MapEntry(key: name, value: restore) in restores.entries) {
    testWidgets('a sign-out while the flow $name leaves it signed out', (
      tester,
    ) async {
      await saved();
      final flow = newFlow();

      final restored = restore(flow);
      final signedOut = flow.signOut();
      await restored;
      await signedOut;

      expect(flow.accountId, isNull);
      expect(flow.personal.fullName, isEmpty);
      expect(await deviceDraft(), isNull);
      final next = newFlow();
      await next.open();
      expect(next.accountId, isNull);
    });
  }

  testWidgets('nothing is taken while the server draft is read', (
    tester,
  ) async {
    await saved();
    final flow = newFlow();
    final hold = server.holdRead = Completer<void>();
    final opened = flow.open();
    await tester.pump();

    expect(flow.isLoaded, isFalse);
    flow.changePersonal(_named('Early'));
    final deleted = flow.startOver();
    server.holdRead = null;
    hold.complete();
    await opened;
    await deleted;

    expect(flow.personal.fullName, _personal.fullName);
    expect((await serverDraft())?.answers.fullName, _personal.fullName);
  });

  testWidgets('a sign-out while the server draft is read restores nothing', (
    tester,
  ) async {
    await saved();
    final flow = newFlow();
    final hold = server.holdRead = Completer<void>();
    final opened = flow.open();
    await tester.pump();

    final signedOut = flow.signOut();
    server.holdRead = null;
    hold.complete();
    await opened;
    await signedOut;

    expect(flow.isLoaded, isFalse);
    expect(flow.personal.fullName, isEmpty);
  });

  testWidgets('Start over deletes the drafts even when its mark cannot be '
      'stored', (tester) async {
    final flow = await saved();
    storage.failsMark = true;
    server.failDelete = true;

    await flow.startOver();
    await flow.retryServerDelete();

    expect(await deviceDraft(), isNull);
    expect(flow.hasUndeletedServerDraft, isTrue);
    server.failDelete = false;
    await flow.retryServerDelete();
    expect(flow.hasUndeletedServerDraft, isFalse);
    expect(await serverDraft(), isNull);
  });

  testWidgets('a sign-out right after an offline Start over leaves nothing to '
      'retry', (tester) async {
    final flow = await saved();
    server.isOnline.value = false;

    final deleted = flow.startOver();
    await flow.signOut();
    await deleted;

    expect(flow.hasUndeletedServerDraft, isFalse);
  });

  testWidgets('signing in while an account is signed in throws and changes '
      'nothing', (tester) async {
    final flow = await saved();

    await expectLater(flow.signIn('bo'), throwsStateError);

    expect(flow.accountId, 'ann');
    expect(flow.personal.fullName, _personal.fullName);
    expect(await DeviceDraftStore(now: () => now).readSignedInAccount(), 'ann');
  });

  testWidgets('a sign-in that waits behind another one throws', (tester) async {
    server = _HeldServer(now: () => now);
    final flow = newFlow();

    final first = flow.signIn('ann');
    final second = expectLater(flow.signIn('bo'), throwsStateError);
    await first;
    await second;

    expect(flow.accountId, 'ann');
  });

  testWidgets('a sign-out clears the device while the server never answers', (
    tester,
  ) async {
    final flow = await signedIn();
    server.hold = Completer();
    flow
      ..changeInterests(_interests)
      ..changePersonal(_personal);
    await tester.pump(_delay);
    expect(await deviceDraft(), isNotNull);

    unawaited(flow.signOut());
    await tester.pump();

    expect(await deviceDraft(), isNull);
    final next = newFlow();
    await next.open();
    expect(next.accountId, isNull);
    await tester.pump(serverDeadline);
  });

  testWidgets('Start over clears the device while the server never answers', (
    tester,
  ) async {
    final flow = await signedIn();
    server.hold = Completer();
    flow
      ..changeInterests(_interests)
      ..changePersonal(_personal);
    await tester.pump(_delay);
    final draftId = (await deviceDraft())?['draftId'];

    unawaited(flow.startOver());
    await tester.pump();

    expect(await deviceDraft(), isNull);
    final marks = DeviceDraftStore(now: () => now)
        .readDiscarded(accountId: 'ann');
    expect(await marks, {draftId});
    await tester.pump(serverDeadline);
  });

  testWidgets('a sign-out right after Start over still deletes the server '
      'draft', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    flow.changePersonal(_named('Slow'));
    await tester.pump(_delay);

    final deleted = flow.startOver();
    final signedOut = flow.signOut();
    server.hold = null;
    hold.complete();
    await deleted;
    await signedOut;

    expect(await serverDraft(), isNull);
  });

  testWidgets('a send that waits when the EndUser signs out is not sent', (
    tester,
  ) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    flow.changePersonal(_named('Slow'));
    await tester.pump(_delay);

    final sent = expectLater(
      flow.submit(password: _password),
      throwsStateError,
    );
    final signedOut = flow.signOut();
    server.hold = null;
    hold.complete();
    await sent;
    await signedOut;

    expect(server.submitted, isEmpty);
  });

  for (final other in [null, 'bo']) {
    final change = other == null ? 'signed out' : 'signed in as another one';
    testWidgets('once another tab $change, a save sends nothing and clears the '
        'flow', (tester) async {
      final flow = await signedIn();
      await signInElsewhere(other);

      flow.changePersonal(_personal);
      await tester.pump(_delay);

      expect(server.saves, 0);
      expect(flow.accountId, isNull);
      expect(flow.isLoaded, isFalse);
      expect(flow.personal.fullName, isEmpty);
      expect(flow.saveStatus, DraftSaveStatus.idle);
      expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
      final device = DeviceDraftStore(now: () => now);
      expect(await device.readSignedInAccount(), other);
    });
  }

  testWidgets('once another tab signed out, a send throws, sends nothing, and '
      'clears the flow', (tester) async {
    final flow = await saved();
    await signInElsewhere(null);

    await expectLater(flow.submit(password: _password), throwsStateError);

    expect(server.submitted, isEmpty);
    expect(flow.accountId, isNull);
  });

  testWidgets('a flow not loaded yet is signed out when it opens again after '
      'another tab signed out', (tester) async {
    await saved();
    server.isOnline.value = false;
    final flow = newFlow();
    await flow.open();
    expect(flow.accountId, 'ann');
    await signInElsewhere(null);

    await flow.open();

    expect(flow.accountId, isNull);
  });

  testWidgets('a server draft of another account is refused', (tester) async {
    await saved();
    server.wrongDraft = ServerDraft(
      draftId: 'b1',
      accountId: 'bo',
      savedAt: now,
      answers: _personal,
    );
    final flow = newFlow();

    await flow.open();

    expect(flow.isLoaded, isFalse);
    expect(flow.personal.fullName, isEmpty);
  });

  final deviceRetries =
      <String, Future<MembershipFlow> Function(MembershipFlow)>{
        'a retry': (flow) async {
          await flow.retryServerDelete();
          return flow;
        },
        'the next open': (_) async {
          final next = newFlow();
          await next.open();
          return next;
        },
      };
  for (final MapEntry(key: name, value: retry) in deviceRetries.entries) {
    testWidgets('$name deletes the device draft that Start over could not '
        'delete', (tester) async {
      final flow = await saved();
      storage.failsDraftDelete = true;
      await flow.startOver();
      expect(await deviceDraft(), isNotNull);
      expect(flow.hasUndeletedServerDraft, isTrue);
      storage.failsDraftDelete = false;

      final retried = await retry(flow);

      expect(await deviceDraft(), isNull);
      expect(retried.interests.topics, isEmpty);
      expect(retried.hasDraft, isFalse);
      expect(retried.hasUndeletedServerDraft, isFalse);
    });
  }

  testWidgets('a step 1 draft the server does not know stays away after a '
      'Start over that could not delete it', (tester) async {
    await saved();
    await DeviceDraftStore(now: () => now).write(_stepOne('ann'));
    final flow = newFlow();
    await flow.open();
    storage.failsDraftDelete = true;
    await flow.startOver();
    storage.failsDraftDelete = false;

    final next = newFlow();
    await next.open();

    expect(next.interests.topics, isEmpty);
    expect(await deviceDraft(), isNull);
  });

  testWidgets("Start over keeps the device draft of another tab's account", (
    tester,
  ) async {
    final flow = await saved();
    await signInElsewhere('bo');
    await DeviceDraftStore(now: () => now).write(_stepOne('bo'));

    await flow.startOver();

    expect((await deviceDraft())?['accountId'], 'bo');
    expect(await serverDraft(), isNull);
  });

  testWidgets("an accepted form keeps the device draft of another tab's "
      'account', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    final sent = flow.submit(password: _password);
    await tester.pump();
    expect(server.submitted, hasLength(1));
    await signInElsewhere('bo');
    await DeviceDraftStore(now: () => now).write(_stepOne('bo'));

    hold.complete();
    await sent;

    expect((await deviceDraft())?['accountId'], 'bo');
  });

  final cleanups = <String, Future<void> Function(MembershipFlow)>{
    'Start over': (flow) => flow.startOver(),
    'the next open': (_) => newFlow().open(),
  };
  for (final MapEntry(key: name, value: cleanUp) in cleanups.entries) {
    testWidgets('a send succeeds when the device cannot delete its draft, and '
        '$name deletes it', (tester) async {
      final flow = await saved();
      storage.failsDraftDelete = true;
      await flow.submit(password: _password);
      expect(await deviceDraft(), isNotNull);
      storage.failsDraftDelete = false;

      await cleanUp(flow);

      expect(await deviceDraft(), isNull);
    });
  }

  testWidgets('an open that another tab signs out meanwhile loads nothing', (
    tester,
  ) async {
    await saved();
    final flow = newFlow();
    final hold = server.holdRead = Completer<void>();
    final opened = flow.open();
    await tester.pump();

    await signInElsewhere(null);
    hold.complete();
    await opened;

    expect(flow.accountId, isNull);
    expect(flow.isLoaded, isFalse);
    expect(flow.personal.nationalId, isEmpty);
  });

  for (final other in [null, 'bo']) {
    testWidgets('opening a loaded flow again shows the account the device now '
        'holds: ${other ?? 'none'}', (tester) async {
      final flow = await saved();
      await signInElsewhere(other);

      await flow.open();

      expect(flow.accountId, other);
      expect(flow.isLoaded, other != null);
      expect(flow.personal.nationalId, isEmpty);
    });
  }

  testWidgets('Start over deletes both drafts', (tester) async {
    final flow = await saved();

    await flow.startOver();

    await expectNoDrafts();
    expect(flow.hasDraft, isFalse);
    expect(flow.hasUndeletedServerDraft, isFalse);
    expect(flow.personal.fullName, isEmpty);
    expect(flow.interests.topics, isEmpty);
    expect(flow.saveStatus, DraftSaveStatus.idle);
  });

  testWidgets("signing out deletes the device draft and keeps the server's", (
    tester,
  ) async {
    final flow = await saved();

    await flow.signOut();

    expect(flow.accountId, isNull);
    expect(flow.isLoaded, isFalse);
    expect(flow.personal.fullName, isEmpty);
    expect(await deviceDraft(), isNull);
    expect(await serverDraft(), isNotNull);
  });

  testWidgets('an accepted form deletes both drafts', (tester) async {
    final flow = await saved();

    await flow.submit(password: _password);

    await expectNoDrafts();
    expect(flow.hasDraft, isFalse);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  testWidgets('Start over offline deletes the device draft, keeps the server '
      'delete to retry, and never offers that draft again', (tester) async {
    final flow = await saved();
    server.isOnline.value = false;

    await flow.startOver();

    expect(await deviceDraft(), isNull);
    expect(flow.hasUndeletedServerDraft, isTrue);
    final offline = newFlow();
    await offline.open();
    expect(offline.hasUndeletedServerDraft, isTrue);
    expect(offline.hasDraft, isFalse);
    server.isOnline.value = true;
    final online = newFlow();
    await online.open();
    expect(online.hasUndeletedServerDraft, isFalse);
    expect(online.hasDraft, isFalse);
    expect(online.personal.fullName, isEmpty);
    expect(await serverDraft(), isNull);
  });

  testWidgets('an edit after Start over offline gets a new draft id', (
    tester,
  ) async {
    final flow = await saved();
    final first = (await deviceDraft())?['draftId'];
    server.isOnline.value = false;
    await flow.startOver();
    server.isOnline.value = true;
    // The server still keeps the first draft, so the new one is the newer.
    now = now.add(const Duration(minutes: 1));

    flow.changePersonal(_named('Again'));
    await flow.saveNow();

    expect((await deviceDraft())?['draftId'], isNot(first));
    expect((await serverDraft())?.answers.fullName, 'Again');
  });

  testWidgets('retryServerDelete online deletes the server draft and clears '
      'the mark', (tester) async {
    final flow = await saved();
    server.isOnline.value = false;
    await flow.startOver();
    await flow.retryServerDelete();
    expect(flow.hasUndeletedServerDraft, isTrue);
    server.isOnline.value = true;

    await flow.retryServerDelete();

    expect(flow.hasUndeletedServerDraft, isFalse);
    expect(await serverDraft(), isNull);
    final marks = DeviceDraftStore(now: () => now)
        .readDiscarded(accountId: 'ann');
    expect(await marks, isEmpty);
  });

  testWidgets('signing out offline deletes the device draft and signs out', (
    tester,
  ) async {
    final flow = await saved();
    server.isOnline.value = false;

    await flow.signOut();

    expect(flow.accountId, isNull);
    expect(await deviceDraft(), isNull);
    final next = newFlow();
    await next.open();
    expect(next.accountId, isNull);
  });

  testWidgets('signing in offline throws and stays signed out', (tester) async {
    server = _HeldServer(now: () => now)..isOnline.value = false;
    final flow = newFlow();

    await expectLater(flow.signIn('ann'), throwsA(isA<ServerUnreachable>()));

    expect(flow.accountId, isNull);
    final next = newFlow();
    await next.open();
    expect(next.accountId, isNull);
  });

  final deletes = <String, Future<void> Function(MembershipFlow)>{
    'Start over': (flow) => flow.startOver(),
    'sign-out': (flow) => flow.signOut(),
    'an accepted form': (flow) => flow.submit(password: _password),
  };
  for (final MapEntry(key: name, value: delete) in deletes.entries) {
    testWidgets('a save that waits, and one that is running, write nothing '
        'back after $name', (tester) async {
      final flow = await signedIn();
      final hold = server.hold = Completer<void>();
      flow.changePersonal(_named('Running'));
      await tester.pump(_delay);
      flow.changePersonal(_named('Waiting'));

      final deleted = delete(flow);
      server.hold = null;
      hold.complete();
      await deleted;
      await tester.pump(_delay);

      expect(await deviceDraft(), isNull);
      // Sign-out keeps the server draft, as the running save left it.
      expect(
        (await serverDraft())?.answers.fullName,
        name == 'sign-out' ? 'Running' : null,
      );
      expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
    });
  }

  testWidgets('answers typed after a Start over during a send stay', (
    tester,
  ) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    final sent = flow.submit(password: _password);
    await tester.pump();

    final deleted = flow.startOver();
    flow.changePersonal(_named('Next'));
    server.hold = null;
    hold.complete();
    await sent;
    await deleted;
    await tester.pump(_delay);

    expect(flow.personal.fullName, 'Next');
    expect((await serverDraft())?.answers.fullName, 'Next');
  });

  testWidgets('a failed send keeps both drafts and the draft id, and the next '
      'send uses it', (tester) async {
    final flow = await saved();
    final draftId = (await deviceDraft())?['draftId'];
    server.isOnline.value = false;

    await expectLater(
      flow.submit(password: _password),
      throwsA(isA<ServerUnreachable>()),
    );
    server.isOnline.value = true;
    expect((await deviceDraft())?['draftId'], draftId);
    expect((await serverDraft())?.draftId, draftId);
    await flow.submit(password: _password);

    expect(server.submitted, [draftId, draftId]);
  });

  testWidgets('a second send after a lost reply uses the same draft id and '
      'succeeds', (tester) async {
    final flow = await saved();
    final draftId = (await deviceDraft())?['draftId'];
    server.loseSubmitReply = true;
    await expectLater(
      flow.submit(password: _password),
      throwsA(isA<ServerUnreachable>()),
    );
    expect((await deviceDraft())?['draftId'], draftId);

    await flow.submit(password: _password);

    expect(server.submitted, [draftId, draftId]);
    expect(flow.isSent, isTrue);
    await expectNoDrafts();
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  });

  void expectClosedElsewhere(MembershipFlow flow) {
    expect(flow.isClosedElsewhere, isTrue);
    expect(flow.isSent, isFalse);
    expect(flow.isSending, isFalse);
    expect(flow.hasDraft, isFalse);
    expect(flow.personal.nationalId, isEmpty);
    expect(flow.unsavedChanges.hasUnsavedChanges, isFalse);
  }

  final closings = <String, Future<void> Function(MembershipFlow)>{
    'sent': (other) => other.submit(password: _password),
    'deleted': (other) => other.startOver(),
  };
  for (final MapEntry(key: name, value: close) in closings.entries) {
    testWidgets('a save of a draft $name in another tab ends the form', (
      tester,
    ) async {
      final flow = await saved();
      final other = newFlow();
      await other.open();
      await close(other);

      flow.changePersonal(_named('Edited'));
      await tester.pump(_delay);

      expectClosedElsewhere(flow);
      await expectNoDrafts();
      flow.startAnother();
      expect(flow.isClosedElsewhere, isFalse);
    });
  }

  testWidgets('a send of changed answers for a draft sent in another tab is '
      'refused, ends the form, and keeps the new draft made there', (
    tester,
  ) async {
    final flow = await saved();
    final other = newFlow();
    await other.open();
    await other.submit(password: _password);
    await DeviceDraftStore(now: () => now).write(_stepOne('ann'));

    flow.changePersonal(_named('Edited'));
    await expectLater(
      flow.submit(password: _password),
      throwsA(isA<DraftClosed>()),
    );

    expectClosedElsewhere(flow);
    expect((await deviceDraft())?['draftId'], 'device-only');
  });

  testWidgets('a send goes out once a save that never ends met its deadline', (
    tester,
  ) async {
    final flow = await saved();
    server.hold = Completer();
    flow.changePersonal(_named('Slow'));
    await tester.pump(_delay);
    server.hold = null;

    unawaited(flow.submit(password: _password));
    await tester.pump(serverDeadline);

    expect(server.submitted, hasLength(1));
    expect(flow.isSent, isTrue);
  });

  testWidgets('a send that never ends counts as an unreachable server', (
    tester,
  ) async {
    final flow = await saved();
    server.hold = Completer();
    Object? error;
    unawaited(
      flow.submit(password: _password).then((_) {}, onError: (e) => error = e),
    );
    await tester.pump(serverDeadline);

    expect(error, isA<ServerUnreachable>());
    expect(flow.isSending, isFalse);
    expect(flow.personal.fullName, _personal.fullName);
  });

  testWidgets('a sign-in that never ends counts as an unreachable server', (
    tester,
  ) async {
    server = _HeldServer(now: () => now)..holdRead = Completer();
    final flow = newFlow();
    Object? error;
    unawaited(flow.signIn('ann').then((_) {}, onError: (e) => error = e));
    await tester.pump(serverDeadline);

    expect(error, isA<ServerUnreachable>());
    expect(flow.accountId, isNull);
  });

  testWidgets('a read that never ends leaves the flow to open again', (
    tester,
  ) async {
    await saved();
    final flow = newFlow();
    server.holdRead = Completer();
    unawaited(flow.open());
    await tester.pump(serverDeadline);
    expect(flow.isReading, isFalse);
    expect(flow.isLoaded, isFalse);

    server.holdRead = null;
    await flow.open();

    expect(flow.isLoaded, isTrue);
  });

  testWidgets('a delete that never ends is left to retry', (tester) async {
    final flow = await saved();
    server.holdDelete = Completer();
    unawaited(flow.startOver());
    await tester.pump(serverDeadline);

    expect(flow.hasUndeletedServerDraft, isTrue);
  });

  testWidgets('it says that it reads the account another tab signed in, also '
      'when an older read ends meanwhile', (tester) async {
    await saved();
    final flow = newFlow();
    final hold = server.holdRead = Completer<void>();
    final older = flow.open();
    await tester.pump();
    await signInElsewhere('bo');
    final newer = flow.open();
    await tester.pump();
    var offersSignIn = false;
    flow.addListener(
      () => offersSignIn |= flow.accountId == null && !flow.isReading,
    );

    server.holdRead = null;
    hold.complete();
    await older;
    await newer;

    expect(offersSignIn, isFalse);
    expect(flow.accountId, 'bo');
    expect(flow.isReading, isFalse);
  });

  testWidgets('it says that it reads until the drafts are read or the read '
      'failed', (tester) async {
    await saved();
    final flow = newFlow();
    expect(flow.isReading, isFalse);
    final hold = server.holdRead = Completer<void>();
    final opened = flow.open();
    await tester.pump();
    expect(flow.isReading, isTrue);
    server.isOnline.value = false;
    server.holdRead = null;
    hold.complete();
    await opened;
    expect(flow.isReading, isFalse);
    expect(flow.isLoaded, isFalse);

    server.isOnline.value = true;
    await flow.open();

    expect(flow.isReading, isFalse);
    expect(flow.isLoaded, isTrue);
  });

  testWidgets('opening again ends the sign-in another tab ended, while a save '
      'still runs', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    flow.changePersonal(_named('Slow'));
    await tester.pump(_delay);
    await signInElsewhere(null);

    unawaited(flow.open());
    await tester.pump();

    expect(flow.accountId, isNull);
    expect(flow.personal.nationalId, isEmpty);
    hold.complete();
    await tester.pump();
  });

  testWidgets('a send is running until its answer, then sent until another one '
      'starts', (tester) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();

    final sent = flow.submit(password: _password);
    expect(flow.isSending, isTrue);
    expect(flow.isSent, isFalse);
    hold.complete();
    await sent;
    expect(flow.isSending, isFalse);
    expect(flow.isSent, isTrue);
    flow.startAnother();

    expect(flow.isSent, isFalse);
  });

  testWidgets('a refused password keeps both drafts and sends nothing', (
    tester,
  ) async {
    final flow = await saved();

    await expectLater(
      flow.submit(password: refusedSamplePassword),
      throwsA(isA<PasswordRefused>()),
    );

    expect(flow.isSending, isFalse);
    expect(flow.isSent, isFalse);
    expect(await deviceDraft(), isNotNull);
    expect((await serverDraft())?.answers.fullName, _personal.fullName);
  });

  testWidgets('a sign-out during a send never leaves it marked as sent', (
    tester,
  ) async {
    final flow = await saved();
    final hold = server.hold = Completer<void>();
    final sent = flow.submit(password: _password);
    await tester.pump();

    await flow.signOut();
    hold.complete();
    await sent;

    expect(flow.isSending, isFalse);
    expect(flow.isSent, isFalse);
  });
}
