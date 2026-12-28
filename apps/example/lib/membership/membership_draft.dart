// The answers of the membership form recipe, and what of them the device
// keeps. The device store takes step 1 alone: no type it accepts holds a
// personal answer.
// A real app keeps this data out of device backups, and personal answers out
// of the app switcher's picture: FLAG_SECURE on Android, a cover view on iOS.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// How long a draft lives after its last save.
const draftLifetime = Duration(days: 30);

const _version = 1;
const _draftKey = 'membership_draft';
const _discardedKey = 'membership_discarded_drafts';
const _accountKey = 'membership_account';

// MARK: - Answers

/// The step 1 answers; the only ones the device's own draft holds.
class InterestAnswers {
  const InterestAnswers({required this.topics, required this.shirtSize});

  final Set<String> topics;
  final String? shirtSize;
}

/// The step 2 and 3 answers; they go to the server alone.
class PersonalAnswers {
  const PersonalAnswers({
    required this.fullName,
    required this.nationalId,
    required this.address,
    required this.phone,
  });

  final String fullName;
  final String nationalId;
  final String address;
  final String phone;
}

/// The draft as the device keeps it.
class DeviceDraft {
  const DeviceDraft({
    required this.draftId,
    required this.accountId,
    required this.savedAt,
    required this.interests,
  });

  final String draftId;
  final String accountId;
  final DateTime savedAt;
  final InterestAnswers interests;
}

/// Returns 16 secure random bytes in hex.
String newDraftId() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

// MARK: - Checks

// Each check returns the text to show under its answer, or null when the
// answer passes.

String? checkTopics(Set<String> topics) =>
    topics.isEmpty ? 'Choose at least one topic' : null;

String? checkShirtSize(String? size) =>
    size == null ? 'Choose a shirt size' : null;

String? checkFullName(String name) =>
    name.trim().isEmpty ? 'Enter your full name' : null;

String? checkNationalId(String id) => RegExp(r'^[0-9]{13}$').hasMatch(id)
    ? null
    : 'Enter the 13 digits of your national ID';

String? checkAddress(String address) =>
    address.trim().isEmpty ? 'Enter your address' : null;

String? checkPhone(String phone) =>
    phone.trim().isEmpty ? 'Enter your phone number' : null;

String? checkPassword(String password) =>
    password.isEmpty ? 'Enter your account password' : null;

// MARK: - Device store

/// Keeps one draft, the discarded draft ids, and the signed-in account on this
/// device.
class DeviceDraftStore {
  DeviceDraftStore({required this._now});

  final DateTime Function() _now;
  final _preferences = SharedPreferencesAsync();
  Future<void> _last = Future.value();

  /// Returns the draft of [accountId], or null.
  ///
  /// Deletes a stored draft that is unreadable, of another account, or
  /// [draftLifetime] old.
  Future<DeviceDraft?> read({required String accountId}) => _inTurn(() async {
    final stored = await _preferences.getString(_draftKey);
    if (stored == null) return null;
    final draft = _decode(stored);
    if (draft != null &&
        draft.accountId == accountId &&
        _now().difference(draft.savedAt) < draftLifetime) {
      return draft;
    }
    await _preferences.remove(_draftKey);
    return null;
  });

  /// Returns false, and stores nothing, when the account of [draft] is not the
  /// one signed in: another tab may have changed it.
  Future<bool> write(DeviceDraft draft) => _inTurn(() async {
    if (draft.accountId != await _readAccount()) return false;
    await _preferences.setString(
      _draftKey,
      jsonEncode({
        'version': _version,
        'draftId': draft.draftId,
        'accountId': draft.accountId,
        'savedAt': draft.savedAt.toUtc().toIso8601String(),
        'topics': [...draft.interests.topics],
        'shirtSize': draft.interests.shirtSize,
      }),
    );
    return true;
  });

  /// Deletes the draft of [accountId], and marks its id and [draftId] as
  /// discarded; the two differ when the server's draft was made elsewhere.
  Future<void> discard({required String accountId, String? draftId}) =>
      _inTurn(() async {
        final ownId = await _readDraftId(accountId);
        final ids = {?draftId, ?ownId};
        try {
          if (ids.isNotEmpty) {
            await _changeMarks(
              accountId,
              (marks) => marks.addAll({for (final id in ids) id: _now()}),
            );
          }
        } finally {
          if (ownId != null) await _preferences.remove(_draftKey);
        }
      });

  /// Discarded drafts that may still be on the server or on this device.
  ///
  /// A mark drops at [draftLifetime] old. A server draft saved after its mark
  /// stays until its own age ends it, and may be offered again till then.
  Future<Set<String>> readDiscarded({required String accountId}) =>
      _inTurn(() => _changeMarks(accountId, (marks) => {...marks.keys}));

  /// Drops the mark, once the draft that [discard] could not delete is gone.
  Future<void> clearDiscarded({
    required String accountId,
    required String draftId,
  }) => _inTurn(() async {
    if (await _readDraftId(accountId) == draftId) {
      await _preferences.remove(_draftKey);
    }
    await _changeMarks(accountId, (marks) => marks.remove(draftId));
  });

  /// The sign-in stub's account; it is on the device, so it works offline.
  ///
  /// Replace it with your own sign-in. It proves nothing, and a session token
  /// never belongs in preferences.
  Future<String?> readSignedInAccount() => _inTurn(_readAccount);

  /// Deletes the draft when [accountId] is not the account signed in so far.
  Future<void> saveSignedInAccount(String? accountId) => _inTurn(() async {
    if (accountId != await _readAccount()) {
      await _preferences.remove(_draftKey);
    }
    if (accountId == null) {
      await _preferences.remove(_accountKey);
    } else {
      await _preferences.setString(_accountKey, accountId);
    }
  });

  // MARK: - Private Methods

  Future<String?> _readAccount() => _preferences.getString(_accountKey);

  /// Returns the id of the stored draft when it is one of [accountId].
  Future<String?> _readDraftId(String accountId) async {
    final stored = await _preferences.getString(_draftKey);
    final draft = stored == null ? null : _decode(stored);
    return draft?.accountId == accountId ? draft?.draftId : null;
  }

  DeviceDraft? _decode(String stored) {
    try {
      if (jsonDecode(stored) case {
        'version': _version,
        'draftId': final String draftId,
        'accountId': final String accountId,
        'savedAt': final String savedAt,
        'topics': final List<Object?> topics,
        'shirtSize': final String? shirtSize,
      }) {
        return DeviceDraft(
          draftId: draftId,
          accountId: accountId,
          savedAt: DateTime.parse(savedAt),
          interests: InterestAnswers(
            topics: topics.whereType<String>().toSet(),
            shirtSize: shirtSize,
          ),
        );
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  /// Runs [change] on the marks of [accountId], each a draft id and the time
  /// it was marked, then stores what is left of every account's marks.
  Future<T> _changeMarks<T>(
    String accountId,
    T Function(Map<String, DateTime> marks) change,
  ) async {
    final all = _decodeDiscarded(await _preferences.getString(_discardedKey));
    for (final marks in all.values) {
      marks.removeWhere((_, at) => _now().difference(at) >= draftLifetime);
    }
    final answer = change(all.putIfAbsent(accountId, () => {}));
    all.removeWhere((_, marks) => marks.isEmpty);
    if (all.isEmpty) {
      await _preferences.remove(_discardedKey);
    } else {
      await _preferences.setString(
        _discardedKey,
        jsonEncode({
          for (final MapEntry(key: account, value: marks) in all.entries)
            account: {
              for (final MapEntry(key: id, value: at) in marks.entries)
                id: at.toUtc().toIso8601String(),
            },
        }),
      );
    }
    return answer;
  }

  /// Returns no marks for a damaged value: its error text would quote ids.
  Map<String, Map<String, DateTime>> _decodeDiscarded(String? stored) {
    if (stored == null) return {};
    try {
      if (jsonDecode(stored) case final Map<String, Object?> accounts
          when accounts.values.every(
            (marks) =>
                marks is Map<String, Object?> &&
                marks.values.every((at) => at is String),
          )) {
        return {
          for (final MapEntry(key: account, value: marks) in accounts.entries)
            account: {
              for (final MapEntry(key: id, value: at)
                  in (marks! as Map<String, Object?>).entries)
                id: DateTime.parse(at! as String),
            },
        };
      }
    } on FormatException {
      return {};
    }
    return {};
  }

  /// Runs [task] after the calls before it, so none overwrites another's work.
  Future<T> _inTurn<T>(Future<T> Function() task) {
    final result = _last.then((_) => task());
    // The caller gets the failure from [result]; the next task still runs.
    _last = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
