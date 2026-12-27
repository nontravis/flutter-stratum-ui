// A stand-in for the server of the membership form recipe. It keeps its data
// on the device, so that a reload can be shown with no server to run.
//
// - It stands in for a server: it is not one, and protects nothing.
// - Give it sample data only, never a real person's.
// - Replace it with your own server before you ship.
//
// A real server proves the account from its session, never from a value the
// app sends. This one takes `accountId` only because it stands in.
//
// This one keeps the ids of accepted and deleted drafts for good. A real
// server sets its own time for how long it keeps them.
//
// A real server also:
// - checks on every call, submit included, that the account owns the draft;
// - deletes with success, and touches no application, when the draft id is
//   unknown, deleted, or accepted;
// - checks the password, limits the tries, and checks every answer again;
// - sets the save time itself, and deletes old drafts on a schedule;
// - refuses a save of a draft it already accepted, and a send of it with other
//   answers;
// - gives each refusal, such as a locked account or an ended session, an error
//   and words of its own, with no Retry that sends the password again;
// - takes TLS alone, refuses calls from other sites when the session is a
//   cookie, and encrypts the stored IDs;
// - keeps one open draft per account; here, one made in another tab stays after
//   a Start over or an accepted form, and is offered later;
// - keeps answers and passwords out of logs, error text, and device backups.
//
// The flow gives up on a call at its deadline. A real client cancels the
// request then, or an older save could land after a newer one.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';

const _serverKey = 'membership_server_stand_in';

/// The one password the stand-in refuses, to show that answer; it checks no
/// other.
const refusedSamplePassword = 'wrong-password';

/// The draft as the server keeps it.
class ServerDraft {
  const ServerDraft({
    required this.draftId,
    required this.accountId,
    required this.savedAt,
    required this.answers,
  });

  final String draftId;
  final String accountId;
  final DateTime savedAt;
  final PersonalAnswers answers;
}

/// The draft id was accepted or deleted, so it takes no more answers.
class DraftClosed implements Exception {
  const DraftClosed();
}

/// The server cannot be reached.
class ServerUnreachable implements Exception {
  const ServerUnreachable();
}

/// The account's password is not right.
class PasswordRefused implements Exception {
  const PasswordRefused();
}

class MembershipServerStandIn {
  MembershipServerStandIn({required this._now});

  final DateTime Function() _now;
  final _preferences = SharedPreferencesAsync();
  Future<void> _last = Future.value();

  /// What [submit] accepted since the start, to know a send that came twice;
  /// in memory alone.
  final Set<String> _accepted = {};

  /// While false, every call throws [ServerUnreachable].
  final ValueNotifier<bool> isOnline = ValueNotifier(true);

  // MARK: - Public Methods

  /// Returns the newest draft of [accountId], or null.
  ///
  /// [draftId] narrows the answer to that draft.
  Future<ServerDraft?> readDraft({
    required String accountId,
    String? draftId,
  }) => _call((data) {
    ServerDraft? newest;
    for (final draft in data.drafts) {
      if (draft.accountId != accountId) continue;
      if (draftId != null && draft.draftId != draftId) continue;
      if (newest == null || draft.savedAt.isAfter(newest.savedAt)) {
        newest = draft;
      }
    }
    return newest;
  });

  /// Throws [DraftClosed], and stores nothing, once this account had the
  /// draft id accepted or deleted it.
  Future<void> saveDraft(ServerDraft draft) => _call((data) {
    if (data.isClosed(draft.accountId, draft.draftId)) {
      throw const DraftClosed();
    }
    data.removeDraft(draft.accountId, draft.draftId);
    data.drafts.add(draft);
  });

  Future<void> deleteDraft({
    required String accountId,
    required String draftId,
  }) => _call((data) {
    data.deleted.putIfAbsent(accountId, () => {}).add(draftId);
    data.removeDraft(accountId, draftId);
  });

  /// Accepts the form once per draft, then deletes that draft. The same
  /// answers sent again succeed: the first reply may have been lost.
  ///
  /// Throws [PasswordRefused] for [refusedSamplePassword], and [DraftClosed]
  /// for a deleted draft or other answers than the accepted ones; both change
  /// nothing. Stores the two ids alone, never an answer or the [password].
  Future<void> submit({
    required String accountId,
    required String draftId,
    required InterestAnswers interests,
    required PersonalAnswers personal,
    required String password,
  }) => _call((data) {
    if (password == refusedSamplePassword) throw const PasswordRefused();
    final sent = jsonEncode([
      accountId,
      draftId,
      [...interests.topics]..sort(),
      interests.shirtSize,
      personal.fullName,
      personal.nationalId,
      personal.address,
      personal.phone,
    ]);
    // An accepted send counts only once it is stored: a store can fail.
    final isStored = data.applications[accountId]?.contains(draftId) ?? false;
    if (isStored && _accepted.contains(sent)) return;
    if (data.isClosed(accountId, draftId)) throw const DraftClosed();
    _accepted.add(sent);
    data.applications.putIfAbsent(accountId, () => {}).add(draftId);
    data.removeDraft(accountId, draftId);
  });

  // MARK: - Private Methods

  /// Runs [change] on the stored data after the calls before it, then stores
  /// the result, without the drafts that are [draftLifetime] old.
  Future<T> _call<T>(T Function(_ServerData data) change) {
    final result = _last.then((_) async {
      if (!isOnline.value) throw const ServerUnreachable();
      final data = _ServerData.decode(await _preferences.getString(_serverKey));
      data.drafts.removeWhere(
        (draft) => _now().difference(draft.savedAt) >= draftLifetime,
      );
      final answer = change(data);
      await _preferences.setString(_serverKey, data.encode());
      return answer;
    });
    // The caller gets the failure from [result]; the next call still runs.
    _last = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

/// All the stand-in stores.
class _ServerData {
  _ServerData(this.drafts, this.applications, this.deleted);

  /// Returns empty data for a damaged value, whose error text would quote
  /// personal answers; the next store replaces it.
  factory _ServerData.decode(String? stored) {
    if (stored == null) return _ServerData.empty();
    try {
      if (jsonDecode(stored) case {
        'drafts': final List<Object?> drafts,
        'applications': final Map<String, Object?> applications,
        'deleted': final Map<String, Object?> deleted,
      }) {
        final decoded = [for (final draft in drafts) _decodeDraft(draft)];
        final accepted = _decodeIds(applications);
        final removed = _decodeIds(deleted);
        if (accepted != null && removed != null && !decoded.contains(null)) {
          return _ServerData([...decoded.nonNulls], accepted, removed);
        }
      }
    } on FormatException {
      return _ServerData.empty();
    }
    return _ServerData.empty();
  }

  _ServerData.empty() : this([], {}, {});

  final List<ServerDraft> drafts;

  /// Accepted draft ids by account, so a form sent twice is one application.
  final Map<String, Set<String>> applications;

  /// Deleted draft ids by account.
  final Map<String, Set<String>> deleted;

  bool isClosed(String accountId, String draftId) =>
      (applications[accountId]?.contains(draftId) ?? false) ||
      (deleted[accountId]?.contains(draftId) ?? false);

  void removeDraft(String accountId, String draftId) => drafts.removeWhere(
    (draft) => draft.accountId == accountId && draft.draftId == draftId,
  );

  String encode() => jsonEncode({
    'drafts': [
      for (final draft in drafts)
        {
          'draftId': draft.draftId,
          'accountId': draft.accountId,
          'savedAt': draft.savedAt.toUtc().toIso8601String(),
          'fullName': draft.answers.fullName,
          'nationalId': draft.answers.nationalId,
          'address': draft.answers.address,
          'phone': draft.answers.phone,
        },
    ],
    'applications': _encodeIds(applications),
    'deleted': _encodeIds(deleted),
  });

  static Map<String, List<String>> _encodeIds(Map<String, Set<String>> ids) => {
    for (final MapEntry(:key, :value) in ids.entries) key: [...value],
  };

  static Map<String, Set<String>>? _decodeIds(Map<String, Object?> json) {
    final ids = <String, Set<String>>{};
    for (final MapEntry(:key, :value) in json.entries) {
      if (value is! List<Object?> || value.any((id) => id is! String)) {
        return null;
      }
      ids[key] = {...value.cast<String>()};
    }
    return ids;
  }

  static ServerDraft? _decodeDraft(Object? json) {
    if (json case {
      'draftId': final String draftId,
      'accountId': final String accountId,
      'savedAt': final String savedAt,
      'fullName': final String fullName,
      'nationalId': final String nationalId,
      'address': final String address,
      'phone': final String phone,
    }) {
      return ServerDraft(
        draftId: draftId,
        accountId: accountId,
        savedAt: DateTime.parse(savedAt),
        answers: PersonalAnswers(
          fullName: fullName,
          nationalId: nationalId,
          address: address,
          phone: phone,
        ),
      );
    }
    return null;
  }
}
