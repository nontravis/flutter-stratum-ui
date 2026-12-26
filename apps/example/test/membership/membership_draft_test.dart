import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';

const _draftKey = 'membership_draft';
const _discardedKey = 'membership_discarded_drafts';

final _savedAt = DateTime.utc(2026, 3);

DeviceDraft _draft({String accountId = 'ann'}) => DeviceDraft(
  draftId: 'd1',
  accountId: accountId,
  savedAt: _savedAt,
  interests: const InterestAnswers(topics: {'design'}, shirtSize: 'M'),
);

void main() {
  late SharedPreferencesAsync preferences;
  late DateTime now;
  late DeviceDraftStore store;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
    now = _savedAt;
    store = DeviceDraftStore(now: () => now);
    await store.saveSignedInAccount('ann');
  });

  test('the device draft holds the version, the two ids, the save time, and '
      'step 1 alone', () async {
    await store.write(_draft());

    final json = jsonDecode((await preferences.getString(_draftKey))!) as Map;

    expect(json.keys.toSet(), {
      'version',
      'draftId',
      'accountId',
      'savedAt',
      'topics',
      'shirtSize',
    });
  });

  test('a draft one second under 30 days old is read, and one 30 days old is '
      'deleted', () async {
    await store.write(_draft());

    now = _savedAt.add(draftLifetime - const Duration(seconds: 1));
    final read = await store.read(accountId: 'ann');

    expect(read?.draftId, 'd1');
    expect(read?.accountId, 'ann');
    expect(read?.savedAt, _savedAt);
    expect(read?.interests.topics, {'design'});
    expect(read?.interests.shirtSize, 'M');

    now = _savedAt.add(draftLifetime);

    expect(await store.read(accountId: 'ann'), isNull);
    expect(await preferences.getString(_draftKey), isNull);
  });

  test('a draft that is not JSON, or has an unknown version, is deleted and '
      'reads as none', () async {
    await store.write(_draft());
    final json = jsonDecode((await preferences.getString(_draftKey))!) as Map;

    for (final stored in [
      'not json',
      jsonEncode({...json, 'version': 2}),
    ]) {
      await preferences.setString(_draftKey, stored);

      expect(await store.read(accountId: 'ann'), isNull, reason: stored);
      expect(await preferences.getString(_draftKey), isNull, reason: stored);
    }
  });

  test('a draft of another account is deleted and reads as none', () async {
    await store.write(_draft());

    expect(await store.read(accountId: 'bob'), isNull);
    expect(await preferences.getString(_draftKey), isNull);
  });

  test('clearing a mark leaves a draft with another id', () async {
    await store.discard(accountId: 'ann', draftId: 'd2');
    await store.write(_draft());

    await store.clearDiscarded(accountId: 'ann', draftId: 'd2');

    expect(await preferences.getString(_draftKey), isNotNull);
  });

  test('a draft written right after a discard began stays', () async {
    await store.write(_draft());

    final discarded = store.discard(accountId: 'ann');
    await store.write(_draft());
    await discarded;

    expect(await preferences.getString(_draftKey), isNotNull);
  });

  test('a discard with no draft and no draft id marks nothing', () async {
    await store.discard(accountId: 'ann');

    expect(await preferences.getString(_discardedKey), isNull);
  });

  test('a discard deletes the draft and keeps its id and the one given, for '
      'their own account, until each is cleared', () async {
    await store.write(_draft());
    await store.discard(accountId: 'ann', draftId: 'd2');

    expect(await preferences.getString(_draftKey), isNull);
    expect(await store.readDiscarded(accountId: 'ann'), {'d1', 'd2'});
    expect(await store.readDiscarded(accountId: 'bob'), isEmpty);

    await store.clearDiscarded(accountId: 'ann', draftId: 'd1');

    expect(await store.readDiscarded(accountId: 'ann'), {'d2'});

    await store.clearDiscarded(accountId: 'ann', draftId: 'd2');

    expect(await preferences.getString(_discardedKey), isNull);
  });

  test('a discard mark 30 days old is dropped, for every account', () async {
    await store.discard(accountId: 'bob', draftId: 'b1');
    now = _savedAt.add(const Duration(days: 1));
    await store.discard(accountId: 'ann', draftId: 'd1');

    now = _savedAt.add(draftLifetime - const Duration(seconds: 1));
    expect(await store.readDiscarded(accountId: 'bob'), {'b1'});

    now = _savedAt.add(draftLifetime);
    expect(await store.readDiscarded(accountId: 'ann'), {'d1'});
    expect(await preferences.getString(_discardedKey), isNot(contains('b1')));
  });

  test('a discard list that is not JSON, or of another shape, is deleted and '
      'reads as empty', () async {
    for (final stored in [
      '{"ann": {"d1"',
      '[]',
      '{"ann": ["d1"]}',
      '{"ann": {"d1": 1}}',
      '{"ann": {"d1": "soon"}}',
    ]) {
      await preferences.setString(_discardedKey, stored);

      expect(
        await store.readDiscarded(accountId: 'ann'),
        isEmpty,
        reason: stored,
      );
      expect(
        await preferences.getString(_discardedKey),
        isNull,
        reason: stored,
      );
    }
  });

  test('signing out or in as another account deletes the draft, and signing in '
      'again as the same one keeps it', () async {
    for (final next in [null, 'bob']) {
      await store.saveSignedInAccount('ann');
      await store.write(_draft());
      await store.saveSignedInAccount('ann');
      expect(await preferences.getString(_draftKey), isNotNull);

      await store.saveSignedInAccount(next);

      expect(await preferences.getString(_draftKey), isNull, reason: '$next');
    }
  });

  test('a draft written for an account that is not signed in is not '
      'stored, and the write says so', () async {
    expect(await store.write(_draft()), isTrue);
    final signedOut = store.saveSignedInAccount(null);

    expect(await store.write(_draft()), isFalse);

    await signedOut;
    expect(await preferences.getString(_draftKey), isNull);
  });

  test('the account read right after a sign-out began is none', () async {
    final signedOut = store.saveSignedInAccount(null);

    expect(await store.readSignedInAccount(), isNull);
    await signedOut;
  });

  test('the signed-in account stays on the device until signed out', () async {
    await store.saveSignedInAccount('ann');

    expect(await DeviceDraftStore(now: () => now).readSignedInAccount(), 'ann');

    await store.saveSignedInAccount(null);

    expect(await store.readSignedInAccount(), isNull);
  });

  test('a new draft id is 16 random bytes in hex', () {
    final ids = {newDraftId(), newDraftId()};

    expect(ids, hasLength(2));
    expect(ids, everyElement(matches(RegExp(r'^[0-9a-f]{32}$'))));
  });

  test('each check passes an answered value and names what is missing', () {
    expect(checkTopics({'design'}), isNull);
    expect(checkTopics({}), isNotNull);
    expect(checkShirtSize('M'), isNull);
    expect(checkShirtSize(null), isNotNull);
    for (final check in [checkFullName, checkAddress, checkPhone]) {
      expect(check('a'), isNull);
      expect(check('  '), isNotNull);
    }
    expect(checkPassword('secret'), isNull);
    expect(checkPassword(''), isNotNull);
  });

  test('a national ID is 13 digits and nothing else', () {
    expect(checkNationalId('1234567890123'), isNull);
    for (final value in ['123456789012', '12345678901234', '123456789012a']) {
      expect(checkNationalId(value), isNotNull, reason: value);
    }
  });
}
