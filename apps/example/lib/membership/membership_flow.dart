// The state of the membership form recipe: the answers, and when their draft
// is saved, restored, and deleted. It is one ChangeNotifier with no state
// library, so you can move it into the one your app uses.
import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';

const _saveDelay = Duration(milliseconds: 500);

/// How long the flow waits for one server call. One with no answer by then
/// counts as [ServerUnreachable], so it holds up no later save, send, or
/// sign-in for good.
const serverDeadline = Duration(seconds: 15);

const _noInterests = InterestAnswers(topics: {}, shirtSize: null);
const _noPersonal = PersonalAnswers(
  fullName: '',
  nationalId: '',
  address: '',
  phone: '',
);

/// The answers a save writes; the password is none of them.
class _Answers {
  const _Answers(this.interests, this.personal);

  final InterestAnswers interests;
  final PersonalAnswers personal;

  bool isSameAs(_Answers other) =>
      setEquals(interests.topics, other.interests.topics) &&
      interests.shirtSize == other.interests.shirtSize &&
      personal.fullName == other.personal.fullName &&
      personal.nationalId == other.personal.nationalId &&
      personal.address == other.personal.address &&
      personal.phone == other.personal.phone;
}

enum MembershipStep { interests, personal, contact, confirm }

enum DraftSaveStatus { idle, saving, saved, failed }

/// Holds the form's answers and keeps their draft.
///
/// Saves, restores, and deletes run one at a time, in the order they were
/// asked for, so an older save never lands after a newer one or a delete. Only
/// what a sign-out and a Start over remove from the device goes at once, so a
/// slow server never keeps it there.
class MembershipFlow extends ChangeNotifier {
  MembershipFlow({
    required this._device,
    required this._server,
    required this._now,
  });

  final DeviceDraftStore _device;
  final MembershipServerStandIn _server;
  final DateTime Function() _now;

  /// Read it to ask before the EndUser leaves with answers not saved yet.
  final UnsavedChangesController unsavedChanges = UnsavedChangesController();

  String? _accountId;
  String? _draftId;
  InterestAnswers _interests = _noInterests;
  PersonalAnswers _personal = _noPersonal;
  DraftSaveStatus _saveStatus = DraftSaveStatus.idle;
  bool _hasDraft = false;
  bool _hasUndeletedServerDraft = false;
  bool _isLoaded = false;
  bool _isReading = false;
  bool _isSending = false;
  bool _isSent = false;
  bool _isClosedElsewhere = false;
  bool _isOnServer = false;

  /// Discarded draft ids by account that the device could not store.
  final Map<String, Set<String>> _unmarked = {};

  /// The last saved answers. Null from the start of a save until one succeeds:
  /// a save that failed may still have reached the server.
  _Answers? _savedAnswers = const _Answers(_noInterests, _noPersonal);

  /// Counts the drops of the answers; a save asked for before one is void.
  int _drops = 0;

  /// Counts the ends of a sign-in; an open, a sign-in, or a send asked for
  /// before one is void.
  int _signOuts = 0;
  Timer? _saveTimer;

  /// The save that waits for its turn; null once it runs or a drop voids it.
  Future<void>? _waitingSave;
  Future<void> _last = Future.value();
  bool _isDisposed = false;

  // MARK: - Properties

  String? get accountId => _accountId;

  InterestAnswers get interests => _interests;

  PersonalAnswers get personal => _personal;

  DraftSaveStatus get saveStatus => _saveStatus;

  bool get hasDraft => _hasDraft;

  /// Names the draft; null until there is one.
  String? get draftId => _draftId;

  /// Whether both drafts were read, so the flow takes answers. False before
  /// [open] or [signIn] read them, after a sign-out, and when the server could
  /// not be reached to read its one; [open] tries again.
  bool get isLoaded => _isLoaded;

  /// Whether the drafts are being read, or wait for their turn, so [isLoaded]
  /// may still turn true. Offer no sign-in meanwhile.
  bool get isReading => _isReading;

  /// Whether a send of this sign-in runs; keep the EndUser on the form until it
  /// ends.
  bool get isSending => _isSending;

  /// Whether the server accepted the last form of this sign-in, until
  /// [startAnother].
  bool get isSent => _isSent;

  /// Whether the server took no more answers for the draft, since it was sent
  /// or deleted elsewhere, so the form ended without them; until
  /// [startAnother].
  bool get isClosedElsewhere => _isClosedElsewhere;

  /// Whether the last form ended, sent or not, until [startAnother].
  bool get isOver => _isSent || _isClosedElsewhere;

  /// Whether Start over could not delete the server's draft yet.
  bool get hasUndeletedServerDraft => _hasUndeletedServerDraft;

  MembershipStep get firstIncompleteStep {
    if (checkTopics(_interests.topics) != null ||
        checkShirtSize(_interests.shirtSize) != null) {
      return MembershipStep.interests;
    }
    if (checkFullName(_personal.fullName) != null ||
        checkNationalId(_personal.nationalId) != null) {
      return MembershipStep.personal;
    }
    if (checkAddress(_personal.address) != null ||
        checkPhone(_personal.phone) != null) {
      return MembershipStep.contact;
    }
    return MembershipStep.confirm;
  }

  // MARK: - Public Methods

  /// Restores the signed-in account and its drafts.
  ///
  /// Call it again when the page comes back into view: a loaded flow keeps its
  /// answers, unless another tab changed the account. That clears it at once,
  /// even while an earlier call waits for the server.
  Future<void> open() async {
    var signOuts = _signOuts;
    final signedIn = await _device.readSignedInAccount();
    if (signOuts != _signOuts) return;
    if (_accountId != null && signedIn != _accountId) {
      _endSignIn();
      signOuts = _signOuts;
    }
    if (_isLoaded || signedIn == null) return;
    _isReading = true;
    _changed();
    await _inTurn(() async {
      try {
        final accountId = await _device.readSignedInAccount();
        if (signOuts != _signOuts) return;
        if (_accountId != null && accountId != _accountId) _endSignIn();
        if (_isLoaded || accountId == null) return;
        await _restore(accountId, _signOuts);
      } finally {
        _endReading(signOuts);
      }
    });
  }

  /// Throws [StateError] while an account is signed in: sign out first. Throws
  /// [ServerUnreachable], and changes nothing, when the server cannot be
  /// reached.
  Future<void> signIn(String accountId) async {
    _checkSignedOut();
    final signOuts = _signOuts;
    await _inTurn(() async {
      // A call before this one may have signed an account in.
      _checkSignedOut();
      await _answered(_server.readDraft(accountId: accountId));
      if (signOuts != _signOuts) return;
      await _device.saveSignedInAccount(accountId);
      await _restore(accountId, signOuts);
    });
  }

  /// Signs out on this device at once, online or not; the server keeps its
  /// draft.
  ///
  /// Throws when the device cannot store it: the next [open] would then find
  /// the account again, so tell the EndUser and call it again.
  Future<void> signOut() {
    _endSignIn();
    return _device.saveSignedInAccount(null);
  }

  /// Does nothing unless [isLoaded].
  void changeInterests(InterestAnswers answers) {
    if (!_isLoaded) return;
    _interests = answers;
    _edited();
  }

  /// Does nothing unless [isLoaded].
  void changePersonal(PersonalAnswers answers) {
    if (!_isLoaded) return;
    _personal = answers;
    _edited();
  }

  /// Saves what is not saved yet, without waiting for the EndUser to stop.
  ///
  /// One save at most waits behind the calls before it. A call made meanwhile
  /// returns that one, so a server with no answer never piles up deadlines.
  ///
  /// A failure shows in [saveStatus] and leaves the answers unsaved. When
  /// another tab ended the sign-in, it sends nothing and clears the flow as
  /// [signOut] does. When the draft was sent or deleted elsewhere, it ends the
  /// form with [isClosedElsewhere].
  Future<void> saveNow() {
    _saveTimer?.cancel();
    return _waitingSave ??= _queueSave();
  }

  /// Clears the answers and deletes both drafts, the device's at once; does
  /// nothing unless [isLoaded]. It never throws: a draft it cannot delete shows
  /// in [hasUndeletedServerDraft].
  Future<void> startOver() {
    final accountId = _accountId;
    if (!_isLoaded || accountId == null) return Future.value();
    final draftId = _draftId;
    _drop();
    _changed();
    final onDevice = _discardOnDevice(accountId, draftId);
    // Even after a sign-out: the EndUser asked for it before.
    return _inTurn(() async {
      await onDevice;
      await _tryDeleteDiscarded(accountId);
    });
  }

  Future<void> retryServerDelete() => _inTurn(() async {
    final accountId = _accountId;
    if (accountId != null) await _tryDeleteDiscarded(accountId);
  });

  /// Sends the form, then deletes both drafts.
  ///
  /// Throws [StateError], and sends nothing, unless [isLoaded] and still signed
  /// in at its turn. Throws [ServerUnreachable] and keeps the drafts and the
  /// draft id, so sending again makes no second application; [PasswordRefused]
  /// keeps them too. Throws [DraftClosed] once the server took other answers
  /// for this draft, or deleted it; the form then ends with
  /// [isClosedElsewhere].
  ///
  /// Never log or show an error of your own server client from here: it may
  /// hold the request, password included.
  Future<void> submit({required String password}) async {
    final accountId = _accountId;
    if (!_isLoaded || accountId == null) {
      throw StateError('Load the flow before you send');
    }
    final draftId = _draftId ??= newDraftId();
    // What the EndUser sent, even when a delete clears the form meanwhile.
    final interests = _interests;
    final personal = _personal;
    final drops = _drops;
    final signOuts = _signOuts;
    _isSending = true;
    _changed();
    try {
      await _inTurn(() async {
        if (!await _isStillSignedIn(accountId, signOuts)) {
          throw StateError('The sign-in ended before the form was sent');
        }
        try {
          await _answered(
            _server.submit(
              accountId: accountId,
              draftId: draftId,
              interests: interests,
              personal: personal,
              password: password,
            ),
          );
        } on DraftClosed {
          if (drops == _drops) await _endClosedDraft(accountId, draftId);
          rethrow;
        }
        // A Start over or sign-out during the send deletes the drafts itself.
        if (drops != _drops) return;
        _drop();
        _isSent = true;
        _changed();
        await _discardOnDevice(accountId, draftId);
        await _tryDeleteDiscarded(accountId);
      });
    } finally {
      _isSending = false;
      _changed();
    }
  }

  /// Ends [isOver], so the form can be filled in again.
  void startAnother() {
    _isSent = false;
    _isClosedElsewhere = false;
    _changed();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _saveTimer?.cancel();
    unsavedChanges.dispose();
    super.dispose();
  }

  // MARK: - Private Methods

  _Answers get _answers => _Answers(_interests, _personal);

  bool get _isSaved => _savedAnswers?.isSameAs(_answers) ?? false;

  void _edited() {
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, saveNow);
    _changed();
  }

  void _changed() {
    if (_isDisposed) return;
    unsavedChanges.hasUnsavedChanges = !_isSaved;
    notifyListeners();
  }

  Future<void> _queueSave() {
    final drops = _drops;
    return _inTurn(() {
      // A drop means that another save may wait by now.
      if (drops == _drops) _waitingSave = null;
      return _save(drops);
    });
  }

  /// Forgets the draft and its answers, and voids the saves asked for so far.
  void _drop() {
    _saveTimer?.cancel();
    _drops++;
    _waitingSave = null;
    _draftId = null;
    _interests = _noInterests;
    _personal = _noPersonal;
    _savedAnswers = _answers;
    _saveStatus = DraftSaveStatus.idle;
    _hasDraft = false;
    _isOnServer = false;
  }

  /// Ends the form of a draft the server takes no more answers for, never under
  /// a new id: that would store an accepted form's answers a second time.
  Future<void> _endClosedDraft(String accountId, String draftId) async {
    _drop();
    _isClosedElsewhere = true;
    _changed();
    try {
      // This draft alone: another tab may have started a new one by now.
      await _device.clearDiscarded(accountId: accountId, draftId: draftId);
    } on Exception {
      // It is offered once more, and its next save ends the form again.
    }
  }

  void _checkSignedOut() {
    if (_accountId != null) throw StateError('Sign out before you sign in');
  }

  /// Whether no sign-out came after [signOuts], here or in another tab; one in
  /// another tab clears the flow.
  Future<bool> _isStillSignedIn(String accountId, int signOuts) async {
    final signedIn = await _device.readSignedInAccount();
    if (signOuts == _signOuts && signedIn != accountId) _endSignIn();
    return signOuts == _signOuts;
  }

  /// Clears the flow; what the device holds is for the caller to change.
  void _endSignIn() {
    _signOuts++;
    _drop();
    _isLoaded = false;
    _isReading = false;
    _isSending = false;
    _isSent = false;
    _isClosedElsewhere = false;
    _accountId = null;
    _hasUndeletedServerDraft = false;
    _changed();
  }

  /// Ends [isReading], unless the sign-in it read for ended after [signOuts]: a
  /// newer read may run by now.
  void _endReading(int signOuts) {
    if (signOuts != _signOuts) return;
    _isReading = false;
    _changed();
  }

  /// Loads the flow once both drafts are read; a server that cannot be reached
  /// leaves it not loaded. Does nothing once a sign-out came after [signOuts].
  Future<void> _restore(String accountId, int signOuts) async {
    if (signOuts != _signOuts) return;
    _accountId = accountId;
    _isReading = true;
    _changed();
    try {
      // Deletes the discarded drafts first, so none of them is read below.
      await _deleteDiscarded(accountId);
      final draft = await _device.read(accountId: accountId);
      final sent =
          (draft == null
              ? null
              : await _answered(
                  _server.readDraft(
                    accountId: accountId,
                    draftId: draft.draftId,
                  ),
                )) ??
          await _answered(_server.readDraft(accountId: accountId));
      if (!await _isStillSignedIn(accountId, signOuts)) return;
      // Never show an account the answers of another one.
      if (sent != null && sent.accountId != accountId) return;
      _draftId = sent?.draftId ?? draft?.draftId;
      _interests = draft?.interests ?? _noInterests;
      _personal = sent?.answers ?? _noPersonal;
      _savedAnswers = _answers;
      _isOnServer = sent != null;
      _hasDraft = draft != null || sent != null;
      _isLoaded = true;
    } on ServerUnreachable {
      // [isLoaded] stays false until [open] is called again.
    } finally {
      _endReading(signOuts);
    }
  }

  /// Never throws: what it cannot do now, [_deleteDiscarded] does later.
  Future<void> _discardOnDevice(String accountId, String? draftId) async {
    try {
      await _device.discard(accountId: accountId, draftId: draftId);
    } on Exception {
      if (draftId != null) (_unmarked[accountId] ??= {}).add(draftId);
    }
  }

  Future<void> _tryDeleteDiscarded(String accountId) async {
    try {
      await _deleteDiscarded(accountId);
    } on Exception {
      // [hasUndeletedServerDraft] says that some are left.
    }
    _changed();
  }

  /// Deletes every discarded draft of [accountId] that is left.
  Future<void> _deleteDiscarded(String accountId) async {
    var isDone = false;
    try {
      final discarded = {
        ...await _device.readDiscarded(accountId: accountId),
        ...?_unmarked[accountId],
      };
      for (final draftId in discarded) {
        await _answered(
          _server.deleteDraft(accountId: accountId, draftId: draftId),
        );
        await _device.clearDiscarded(accountId: accountId, draftId: draftId);
        _unmarked[accountId]?.remove(draftId);
      }
      isDone = true;
    } finally {
      // Another account may be signed in by now.
      if (accountId == _accountId) _hasUndeletedServerDraft = !isDone;
    }
  }

  /// Writes the newest answers until none is unsaved or a drop voids it.
  Future<void> _save(int drops) async {
    if (drops != _drops || _isSaved) return;
    try {
      while (drops == _drops && !_isSaved) {
        final answers = _answers;
        _savedAnswers = null;
        _saveStatus = DraftSaveStatus.saving;
        _changed();
        await _write(answers, drops);
        if (drops != _drops) return;
        _savedAnswers = answers;
      }
      _saveStatus = DraftSaveStatus.saved;
    } on DraftClosed {
      if (drops != _drops) return;
      return _endClosedDraft(_accountId!, _draftId!);
    } on Exception {
      // Never log it: its text may quote an answer or an id.
      if (drops != _drops) return;
      _saveStatus = DraftSaveStatus.failed;
    }
    _changed();
  }

  Future<void> _write(_Answers answers, int drops) async {
    final accountId = _accountId!;
    final draftId = _draftId ??= newDraftId();
    final personal = answers.personal;
    final savedAt = _now();
    final isStored = await _device.write(
      DeviceDraft(
        draftId: draftId,
        accountId: accountId,
        savedAt: savedAt,
        interests: answers.interests,
      ),
    );
    if (drops != _drops) return;
    if (!isStored) return _endSignIn();
    _hasDraft = true;
    // Once on the server, cleared answers are sent too.
    final hasPersonal = [
      personal.fullName,
      personal.nationalId,
      personal.address,
      personal.phone,
    ].any((answer) => answer.isNotEmpty);
    if (!hasPersonal && !_isOnServer) return;
    // Set before the call: one with no answer may still have reached it.
    _isOnServer = true;
    await _answered(
      _server.saveDraft(
        ServerDraft(
          draftId: draftId,
          accountId: accountId,
          savedAt: savedAt,
          answers: personal,
        ),
      ),
    );
  }

  /// The answer of a server [call], waited for until [serverDeadline].
  Future<T> _answered<T>(Future<T> call) => call.timeout(
    serverDeadline,
    onTimeout: () => throw const ServerUnreachable(),
  );

  /// Runs [task] after the calls before it, so none overwrites another's work.
  Future<T> _inTurn<T>(Future<T> Function() task) {
    final result = _last.then((_) => task());
    // The caller gets the failure from [result]; the next task still runs.
    _last = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
