import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';

const _serverKey = 'membership_server_stand_in';

final _savedAt = DateTime.utc(2026, 3);

const _personal = PersonalAnswers(
  fullName: 'Ann Example',
  nationalId: '1234567890123',
  address: '1 Sample Road',
  phone: '0800000000',
);

ServerDraft _draft(
  String draftId, {
  String accountId = 'ann',
  Duration after = Duration.zero,
}) => ServerDraft(
  draftId: draftId,
  accountId: accountId,
  savedAt: _savedAt.add(after),
  answers: _personal,
);

/// Device storage that can be full.
base class _Storage extends InMemorySharedPreferencesAsync {
  _Storage() : super.empty();

  bool isFull = false;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (isFull) throw Exception('storage');
    return super.setString(key, value, options);
  }
}

void main() {
  late _Storage storage;
  late SharedPreferencesAsync preferences;
  late DateTime now;
  late MembershipServerStandIn server;

  setUp(() {
    storage = _Storage();
    SharedPreferencesAsyncPlatform.instance = storage;
    preferences = SharedPreferencesAsync();
    now = _savedAt;
    server = MembershipServerStandIn(now: () => now);
  });

  Future<Map<String, Object?>> stored() async =>
      jsonDecode((await preferences.getString(_serverKey))!)
          as Map<String, Object?>;

  Future<void> submit(
    String draftId, {
    String accountId = 'ann',
    String password = 'sample-secret',
    PersonalAnswers personal = _personal,
  }) => server.submit(
    accountId: accountId,
    draftId: draftId,
    interests: const InterestAnswers(topics: {'design'}, shirtSize: 'M'),
    personal: personal,
    password: password,
  );

  test('the data is there for a new stand-in on the same device, under a key '
      'of its own', () async {
    await server.saveDraft(_draft('d1'));

    final read = await MembershipServerStandIn(now: () => now)
        .readDraft(accountId: 'ann');

    expect(read?.draftId, 'd1');
    expect(read?.accountId, 'ann');
    expect(read?.savedAt, _savedAt);
    expect(read?.answers.fullName, _personal.fullName);
    expect(read?.answers.nationalId, _personal.nationalId);
    expect(read?.answers.address, _personal.address);
    expect(read?.answers.phone, _personal.phone);
    expect(await preferences.getKeys(), {_serverKey});
  });

  test('another account gets no draft, even with its id', () async {
    await server.saveDraft(_draft('d1'));

    expect(await server.readDraft(accountId: 'bob', draftId: 'd1'), isNull);
    await server.deleteDraft(accountId: 'bob', draftId: 'd1');

    expect(await server.readDraft(accountId: 'ann'), isNotNull);
  });

  test('with no draft id an account gets its own newest draft', () async {
    await server.saveDraft(_draft('old'));
    await server.saveDraft(_draft('new', after: const Duration(hours: 2)));
    await server.saveDraft(_draft('mid', after: const Duration(hours: 1)));
    await server.saveDraft(
      _draft('bob', accountId: 'bob', after: const Duration(hours: 3)),
    );

    final newest = await server.readDraft(accountId: 'ann');

    expect(newest?.draftId, 'new');
  });

  test('the same draft id sent twice makes one application and both calls '
      'succeed', () async {
    await submit('d1');
    await submit('d1');

    expect((await stored())['applications'], {
      'ann': ['d1'],
    });
  });

  test('a send the device could not store is stored when sent again', () async {
    await server.saveDraft(_draft('d1'));
    storage.isFull = true;
    await expectLater(submit('d1'), throwsException);
    storage.isFull = false;

    await submit('d1');

    expect((await stored())['applications'], {
      'ann': ['d1'],
    });
  });

  test('a send the device could not store is refused once its draft is '
      'deleted', () async {
    storage.isFull = true;
    await expectLater(submit('d1'), throwsException);
    storage.isFull = false;
    await server.deleteDraft(accountId: 'ann', draftId: 'd1');

    await expectLater(submit('d1'), throwsA(isA<DraftClosed>()));
  });

  test('an accepted draft id sent again with other answers is refused, and '
      'the first application stays', () async {
    await submit('d1');

    await expectLater(
      submit(
        'd1',
        personal: const PersonalAnswers(
          fullName: 'Ann Example',
          nationalId: '1234567890123',
          address: '2 Sample Road',
          phone: '0800000000',
        ),
      ),
      throwsA(isA<DraftClosed>()),
    );

    expect((await stored())['applications'], {
      'ann': ['d1'],
    });
  });

  test(
    'a send of a deleted draft id is refused and makes no application',
    () async {
      await server.deleteDraft(accountId: 'ann', draftId: 'd1');

      await expectLater(submit('d1'), throwsA(isA<DraftClosed>()));

      expect((await stored())['applications'], isEmpty);
    },
  );

  test('another account that sends the same draft id takes over no '
      'application', () async {
    await submit('d1');
    await submit('d1', accountId: 'bob');

    expect((await stored())['applications'], {
      'ann': ['d1'],
      'bob': ['d1'],
    });
  });

  test('a save of an accepted draft id stores nothing and says the draft is '
      'closed', () async {
    await server.saveDraft(_draft('d1'));
    await submit('d1');

    await expectLater(
      server.saveDraft(_draft('d1')),
      throwsA(isA<DraftClosed>()),
    );

    expect((await stored())['drafts'], isEmpty);
  });

  test('a save of a deleted draft id stores nothing and says the draft is '
      'closed', () async {
    await server.deleteDraft(accountId: 'ann', draftId: 'd1');

    await expectLater(
      server.saveDraft(_draft('d1')),
      throwsA(isA<DraftClosed>()),
    );

    expect(await server.readDraft(accountId: 'ann'), isNull);
  });

  test('a delete by another account does not close the draft id', () async {
    await server.saveDraft(_draft('d1'));
    await server.deleteDraft(accountId: 'bob', draftId: 'd1');

    await server.saveDraft(_draft('d1', after: const Duration(hours: 1)));

    final read = await server.readDraft(accountId: 'ann');
    expect(read?.savedAt, _savedAt.add(const Duration(hours: 1)));
  });

  test('a damaged stored value reads as no draft and is replaced', () async {
    const nationalId = '1234567890123';
    for (final value in [
      '{"drafts": [{"nationalId": "$nationalId"',
      '["$nationalId"]',
      '{"drafts": [{"nationalId": "$nationalId"}], "applications": {}, '
          '"deleted": {}}',
      '{"drafts": [], "applications": {"ann": "$nationalId"}, "deleted": {}}',
    ]) {
      await preferences.setString(_serverKey, value);

      expect(await server.readDraft(accountId: 'ann'), isNull, reason: value);
      expect(
        await preferences.getString(_serverKey),
        isNot(contains(nationalId)),
        reason: value,
      );
    }
  });

  test('an accepted form deletes the server draft', () async {
    await server.saveDraft(_draft('d1'));

    await submit('d1');

    expect(await server.readDraft(accountId: 'ann'), isNull);
    expect((await stored())['drafts'], isEmpty);
  });

  test('a server draft 30 days old is deleted', () async {
    await server.saveDraft(_draft('d1'));

    now = _savedAt.add(draftLifetime - const Duration(seconds: 1));
    expect(await server.readDraft(accountId: 'ann'), isNotNull);

    now = _savedAt.add(draftLifetime);
    expect(await server.readDraft(accountId: 'ann'), isNull);
    expect((await stored())['drafts'], isEmpty);
  });

  test('the stored data never holds the password', () async {
    await server.saveDraft(_draft('d1'));
    await submit('d1', password: 'sample-secret');

    expect(
      await preferences.getString(_serverKey),
      isNot(contains('sample-secret')),
    );
  });

  test('a delete and a save sent together both take effect', () async {
    await server.saveDraft(_draft('d1'));

    await (
      server.deleteDraft(accountId: 'ann', draftId: 'd1'),
      server.saveDraft(_draft('d2')),
    ).wait;

    expect((await stored())['drafts'], [containsPair('draftId', 'd2')]);
  });

  test('offline, each call throws and changes nothing', () async {
    await server.saveDraft(_draft('d1'));
    final before = await preferences.getString(_serverKey);
    server.isOnline.value = false;
    now = _savedAt.add(draftLifetime);

    final calls = <String, Future<void> Function()>{
      'readDraft': () => server.readDraft(accountId: 'ann'),
      'saveDraft': () => server.saveDraft(_draft('d2')),
      'deleteDraft': () => server.deleteDraft(accountId: 'ann', draftId: 'd1'),
      'submit': () => submit('d1'),
    };
    for (final MapEntry(key: name, value: call) in calls.entries) {
      await expectLater(
        call(),
        throwsA(isA<ServerUnreachable>()),
        reason: name,
      );
    }

    expect(await preferences.getString(_serverKey), before);
  });
}
