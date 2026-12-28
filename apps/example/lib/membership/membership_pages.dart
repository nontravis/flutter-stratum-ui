// The pages of the membership form recipe: the start page, the page that offers
// to go on with a draft, and the four steps. Each takes a footer, which the
// recipe fills with its demo parts; your app passes none.
import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:go_router/go_router.dart' show GoRouterHelper;
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_flow.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';

const _membershipPath = '/membership';

/// The account of the sign-in stub; your own sign-in gives a real one.
const _sampleAccount = 'sample-member';

/// How long the way out of the form waits for a save that is about to end.
const _leaveWait = Duration(seconds: 1);

/// The widest the form grows, so its lines stay easy to read.
const _formWidth = 560.0;

const _topics = {
  'design': 'Design',
  'engineering': 'Engineering',
  'business': 'Business',
};

const _shirtSizes = ['S', 'M', 'L', 'XL'];

extension MembershipStepLocation on MembershipStep {
  String get path => '$_membershipPath/$name';
}

extension on MembershipStep {
  String get title => switch (this) {
    MembershipStep.interests => 'Interests',
    MembershipStep.personal => 'About you',
    MembershipStep.contact => 'Contact',
    MembershipStep.confirm => 'Confirm',
  };
}

extension on PersonalAnswers {
  PersonalAnswers copyWith({
    String? fullName,
    String? nationalId,
    String? address,
    String? phone,
  }) => PersonalAnswers(
    fullName: fullName ?? this.fullName,
    nationalId: nationalId ?? this.nationalId,
    address: address ?? this.address,
    phone: phone ?? this.phone,
  );
}

/// What a page can show of the form.
enum _FormState { signedOut, reading, unread, loaded }

extension on MembershipFlow {
  _FormState get formState {
    if (isLoaded) return _FormState.loaded;
    // Also before the account is known: another tab may have signed one in.
    if (isReading) return _FormState.reading;
    return accountId == null ? _FormState.signedOut : _FormState.unread;
  }
}

// MARK: - Start page

/// Signs the EndUser in and out, and opens the form.
class MembershipStartPage extends StatefulWidget {
  const MembershipStartPage({super.key, required this.flow, this.footer});

  final MembershipFlow flow;
  final Widget? footer;

  @override
  State<MembershipStartPage> createState() => _MembershipStartPageState();
}

class _MembershipStartPageState extends State<MembershipStartPage> {
  bool _isSigningIn = false;
  bool _hasSignInFailed = false;
  bool _hasSignOutFailed = false;

  MembershipFlow get _flow => widget.flow;

  Future<void> _signIn() async {
    setState(() {
      _isSigningIn = true;
      _hasSignInFailed = false;
      _hasSignOutFailed = false;
    });
    var hasFailed = false;
    try {
      await _flow.signIn(_sampleAccount);
    } on Exception {
      hasFailed = true;
    } on StateError {
      // An account was signed in meanwhile; the page shows it.
    } finally {
      if (mounted) {
        setState(() {
          _isSigningIn = false;
          _hasSignInFailed = hasFailed;
        });
      }
    }
  }

  Future<void> _signOut() async {
    var hasFailed = false;
    try {
      await _flow.signOut();
    } on Exception {
      hasFailed = true;
    }
    if (mounted) setState(() => _hasSignOutFailed = hasFailed);
  }

  void _openForm() {
    _flow.startAnother();
    context.go(_membershipPath);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _flow,
      builder: (context, _) => _Page(
        title: 'Membership application',
        formState: _flow.formState,
        takesFocusOnReturn: true,
        footer: widget.footer,
        children: [
          if (_flow.isSent)
            const StratumAlert(
              feedbackState: FeedbackState.positive,
              title: 'Your application was sent',
              description: 'There is nothing more to do.',
            ),
          if (_flow.isClosedElsewhere)
            const StratumAlert(
              feedbackState: FeedbackState.warning,
              title: 'This application was already sent or deleted',
              description:
                  'That happened in another window, on another device, or by '
                  'an earlier send that got no answer. Your latest changes here '
                  'were not sent.',
            ),
          if (_hasSignInFailed)
            const StratumAlert(
              feedbackState: FeedbackState.negative,
              title: 'You are not signed in',
              description: 'Check your connection, then sign in again.',
            ),
          if (_hasSignOutFailed)
            Builder(
              builder: (context) => StratumAlert(
                feedbackState: FeedbackState.negative,
                title: 'You are still signed in on this device',
                description: 'The sign-out was not stored. Try again.',
                primaryButton: StratumButton(
                  label: 'Retry',
                  onPressed: () {
                    _Page.focusTitle(context);
                    unawaited(_signOut());
                  },
                ),
              ),
            ),
          if (_flow.formState == _FormState.signedOut || _isSigningIn) ...[
            const _Words(
              'Apply in four short steps. Sign in first: your answers are kept '
              'on our server as you type, so you can go on later.',
            ),
            StratumButton(
              label: 'Sign in with a sample account',
              loading: _isSigningIn,
              onPressed: _signIn,
            ),
          ] else ...[
            const _Words(
              'Four short steps. Your answers are kept on our server as you '
              'type, for 30 days, so you can stop and go on later.',
            ),
            if (_flow.isLoaded) ...[
              if (_flow.hasUndeletedServerDraft) _UndeletedDraft(flow: _flow),
              StratumButton(
                label: _flow.isOver
                    ? 'Start another application'
                    : 'Open the application form',
                onPressed: _openForm,
              ),
            ] else
              _NotLoaded(flow: _flow),
            StratumButton(
              label: 'Sign out',
              style: StratumButtonStyle.outline,
              onPressed: _signOut,
            ),
          ],
        ],
      ),
    );
  }
}

// MARK: - Resume page

/// Offers to go on with the draft or to start over.
class MembershipResumePage extends StatelessWidget {
  const MembershipResumePage({super.key, required this.flow, this.footer});

  final MembershipFlow flow;
  final Widget? footer;

  Future<void> _startOver(BuildContext context) async {
    final draftId = flow.draftId;
    final isSure = await showAlertModal<bool>(
      context,
      builder: (alert) => StratumAlertModal(
        feedbackState: FeedbackState.negative,
        title: 'Delete your answers?',
        description: 'Your answers will be deleted and cannot come back.',
        primaryButton: StratumButton(
          label: 'Delete and start over',
          style: StratumButtonStyle.destructive,
          onPressed: () => Navigator.of(alert).pop(true),
        ),
        secondaryButton: StratumButton(
          label: 'Keep my answers',
          onPressed: () => Navigator.of(alert).pop(false),
        ),
      ),
    );
    // Another account's draft may have been read while the question showed.
    if ((isSure ?? false) && flow.draftId == draftId) await flow.startOver();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: flow,
      builder: (context, _) => _Page(
        title: 'Go on with your application?',
        formState: flow.formState,
        footer: footer,
        children: [
          if (flow.isLoaded) ...[
            if (flow.hasUndeletedServerDraft) _UndeletedDraft(flow: flow),
            const _Words('Your earlier answers are kept.'),
            StratumButton(
              label: 'Continue',
              onPressed: () => context.go(flow.firstIncompleteStep.path),
            ),
            StratumButton(
              label: 'Start over',
              style: StratumButtonStyle.outline,
              onPressed: () => _startOver(context),
            ),
          ] else
            _NotLoaded(flow: flow),
          StratumButton(
            label: 'Back',
            style: StratumButtonStyle.ghost,
            onPressed: () => context.go('/'),
          ),
        ],
      ),
    );
  }
}

// MARK: - Steps

class MembershipStepPage extends StatelessWidget {
  const MembershipStepPage({
    super.key,
    required this.step,
    required this.flow,
    this.footer,
  });

  final MembershipStep step;
  final MembershipFlow flow;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => switch (step) {
    MembershipStep.interests => _InterestsStep(flow: flow, footer: footer),
    MembershipStep.personal => _TextStep(
      step: step,
      flow: flow,
      fields: _personalFields,
      footer: footer,
    ),
    MembershipStep.contact => _TextStep(
      step: step,
      flow: flow,
      fields: _contactFields,
      footer: footer,
    ),
    MembershipStep.confirm => _ConfirmStep(flow: flow, footer: footer),
  };
}

/// What every step shows around its [fields]: the way back, the save status,
/// and the one main button.
class _StepFrame extends StatefulWidget {
  const _StepFrame({
    required this.step,
    required this.flow,
    required this.fields,
    this.nextLabel = 'Next',
    this.nextFocus,
    required this.onNext,
    required this.footer,
  });

  final MembershipStep step;
  final MembershipFlow flow;
  final List<Widget> fields;
  final String nextLabel;

  /// Finds the main button, for a step that moves the focus there itself.
  final FocusNode? nextFocus;

  final VoidCallback onNext;
  final Widget? footer;

  @override
  State<_StepFrame> createState() => _StepFrameState();
}

class _StepFrameState extends State<_StepFrame> {
  final _ownNextFocus = FocusNode();
  bool _isLeaving = false;

  FocusNode get _nextFocus => widget.nextFocus ?? _ownNextFocus;

  @override
  void dispose() {
    _ownNextFocus.dispose();
    super.dispose();
  }

  Future<void> _back() async {
    final flow = widget.flow;
    if (flow.isSending || _isLeaving) return;
    if (flow.isLoaded && widget.step != MembershipStep.values.first) {
      unawaited(flow.saveNow());
      return context.go(MembershipStep.values[widget.step.index - 1].path);
    }
    if (flow.unsavedChanges.hasUnsavedChanges) {
      setState(() => _isLeaving = true);
      // A save that ends in time spares the EndUser the question.
      await flow.saveNow().timeout(_leaveWait, onTimeout: () {});
      if (!mounted) return;
      setState(() => _isLeaving = false);
    }
    context.go('/');
  }

  /// Saves again. The button that asked for it goes away, so the focus moves
  /// on to the main one.
  void _retrySave() {
    unawaited(widget.flow.saveNow());
    _focusInside(_nextFocus);
  }

  /// The words above the buttons; on the last step nothing says that the
  /// password is saved.
  Widget? get _status {
    final flow = widget.flow;
    if (flow.isSending) return const _LiveWords('Sending your application');
    if (widget.step == MembershipStep.confirm &&
        flow.saveStatus != DraftSaveStatus.failed) {
      return null;
    }
    return _SaveStatus(status: flow.saveStatus, onRetry: _retrySave);
  }

  @override
  Widget build(BuildContext context) {
    final flow = widget.flow;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_back());
      },
      child: ListenableBuilder(
        listenable: flow,
        builder: (context, _) {
          final back = StratumButton(
            label: 'Back',
            style: StratumButtonStyle.outline,
            disabled: flow.isSending,
            loading: _isLeaving,
            onPressed: _back,
          );
          return _Page(
            title: widget.step.title,
            step: widget.step,
            formState: flow.formState,
            footer: widget.footer,
            children: flow.isLoaded
                ? [
                    if (flow.hasUndeletedServerDraft)
                      _UndeletedDraft(flow: flow),
                    ...widget.fields,
                    ?_status,
                    RowLayout(
                      gap: 12,
                      children: [
                        back,
                        Expanded(
                          child: _FocusTarget(
                            node: _nextFocus,
                            child: StratumButton(
                              label: widget.nextLabel,
                              loading: flow.isSending,
                              disabled: _isLeaving,
                              onPressed: widget.onNext,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]
                : [_NotLoaded(flow: flow), back],
          );
        },
      ),
    );
  }
}

/// Saves at once, then opens the step after [step].
void _goToNext(BuildContext context, MembershipFlow flow, MembershipStep step) {
  unawaited(flow.saveNow());
  context.go(MembershipStep.values[step.index + 1].path);
}

/// Moves focus to the first control inside the [_FocusTarget] of [target].
void _focusInside(FocusNode target) =>
    target.traversalDescendants.firstOrNull?.requestFocus();

/// Moves focus to the first of [errors] whose text is not null; returns false
/// when none has one.
bool _focusFirstError(Map<FocusNode, String?> errors) {
  final node = errors.keys.where((node) => errors[node] != null).firstOrNull;
  if (node == null) return false;
  _focusInside(node);
  // After the frame that draws the error, so the label and the error are both
  // in view.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final field = node.context;
    if (field != null && field.mounted) {
      unawaited(Scrollable.ensureVisible(field));
    }
  });
  return true;
}

/// Finds the control inside [child], and the whole of it, label included, for
/// a component that takes no focus node of that kind.
class _FocusTarget extends StatelessWidget {
  const _FocusTarget({required this.node, required this.child});

  final FocusNode node;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: node,
    canRequestFocus: false,
    skipTraversal: true,
    child: child,
  );
}

class _InterestsStep extends StatefulWidget {
  const _InterestsStep({required this.flow, required this.footer});

  final MembershipFlow flow;
  final Widget? footer;

  @override
  State<_InterestsStep> createState() => _InterestsStepState();
}

class _InterestsStepState extends State<_InterestsStep> {
  final _topicsFocus = FocusNode();
  final _sizeFocus = FocusNode();
  bool _showsErrors = false;

  MembershipFlow get _flow => widget.flow;

  String? get _topicsError =>
      _showsErrors ? checkTopics(_flow.interests.topics) : null;

  String? get _sizeError =>
      _showsErrors ? checkShirtSize(_flow.interests.shirtSize) : null;

  @override
  void dispose() {
    _topicsFocus.dispose();
    _sizeFocus.dispose();
    super.dispose();
  }

  void _next() {
    setState(() => _showsErrors = true);
    if (_focusFirstError({
      _topicsFocus: _topicsError,
      _sizeFocus: _sizeError,
    })) {
      return;
    }
    _goToNext(context, _flow, MembershipStep.interests);
  }

  void _pickTopic(String topic, {required bool? isPicked}) {
    final topics = {..._flow.interests.topics};
    isPicked ?? false ? topics.add(topic) : topics.remove(topic);
    _flow.changeInterests(
      InterestAnswers(topics: topics, shirtSize: _flow.interests.shirtSize),
    );
  }

  void _pickSize(String? size) => _flow.changeInterests(
    InterestAnswers(topics: _flow.interests.topics, shirtSize: size),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _flow,
      builder: (context, _) => _StepFrame(
        step: MembershipStep.interests,
        flow: _flow,
        footer: widget.footer,
        onNext: _next,
        fields: [
          _FocusTarget(
            node: _topicsFocus,
            child: StratumCheckboxGroup(
              groupLabel: 'Topics you like',
              groupHelperText: 'Choose one or more',
              groupErrorText: _topicsError,
              children: [
                for (final MapEntry(key: topic, value: label)
                    in _topics.entries)
                  StratumLeftCheckbox(
                    value: _flow.interests.topics.contains(topic),
                    label: label,
                    onChanged: (isPicked) =>
                        _pickTopic(topic, isPicked: isPicked),
                  ),
              ],
            ),
          ),
          _FocusTarget(
            node: _sizeFocus,
            child: StratumRadioGroup<String>(
              groupLabel: 'Shirt size',
              groupHelperText: 'For your welcome gift',
              groupErrorText: _sizeError,
              groupValue: _flow.interests.shirtSize,
              onChanged: _pickSize,
              children: [
                for (final size in _shirtSizes)
                  StratumLeftRadio<String>(value: size, label: size),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One text answer of the steps the server keeps.
class _TextField {
  const _TextField({
    required this.label,
    this.helperText,
    required this.keyboardType,
    this.autofillHints,
    this.formatters,
    required this.read,
    required this.change,
    required this.check,
  });

  final String label;
  final String? helperText;
  final TextInputType keyboardType;

  /// Null keeps the answer from autofill; an empty list would offer it.
  final List<String>? autofillHints;

  final List<TextInputFormatter>? formatters;
  final String Function(PersonalAnswers answers) read;
  final PersonalAnswers Function(PersonalAnswers answers, String text) change;
  final String? Function(String text) check;
}

final _personalFields = [
  _TextField(
    label: 'Full name',
    keyboardType: TextInputType.name,
    autofillHints: const [AutofillHints.name],
    read: (answers) => answers.fullName,
    change: (answers, text) => answers.copyWith(fullName: text),
    check: checkFullName,
  ),
  _TextField(
    label: 'National ID',
    helperText: '13 digits',
    keyboardType: TextInputType.number,
    // A pasted ID may hold spaces or dashes.
    formatters: [FilteringTextInputFormatter.digitsOnly],
    read: (answers) => answers.nationalId,
    change: (answers, text) => answers.copyWith(nationalId: text),
    check: checkNationalId,
  ),
];

final _contactFields = [
  _TextField(
    label: 'Address',
    keyboardType: TextInputType.streetAddress,
    autofillHints: const [AutofillHints.fullStreetAddress],
    read: (answers) => answers.address,
    change: (answers, text) => answers.copyWith(address: text),
    check: checkAddress,
  ),
  _TextField(
    label: 'Phone number',
    keyboardType: TextInputType.phone,
    autofillHints: const [AutofillHints.telephoneNumber],
    read: (answers) => answers.phone,
    change: (answers, text) => answers.copyWith(phone: text),
    check: checkPhone,
  ),
];

class _TextStep extends StatefulWidget {
  const _TextStep({
    required this.step,
    required this.flow,
    required this.fields,
    required this.footer,
  });

  final MembershipStep step;
  final MembershipFlow flow;
  final List<_TextField> fields;
  final Widget? footer;

  @override
  State<_TextStep> createState() => _TextStepState();
}

class _TextStepState extends State<_TextStep> {
  late final _texts = {
    for (final field in widget.fields)
      field: TextEditingController(text: field.read(_flow.personal)),
  };
  late final _nodes = {for (final field in widget.fields) field: FocusNode()};
  bool _showsErrors = false;

  MembershipFlow get _flow => widget.flow;

  @override
  void initState() {
    super.initState();
    _flow.addListener(_follow);
  }

  @override
  void dispose() {
    _flow.removeListener(_follow);
    for (final text in _texts.values) {
      text.dispose();
    }
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// Shows what the flow holds when it changed by itself: read late, or
  /// cleared with the account.
  void _follow() {
    for (final MapEntry(key: field, value: text) in _texts.entries) {
      final answer = field.read(_flow.personal);
      if (text.text != answer) text.text = answer;
    }
  }

  String? _errorOf(_TextField field) =>
      _showsErrors ? field.check(field.read(_flow.personal)) : null;

  void _next() {
    setState(() => _showsErrors = true);
    if (_focusFirstError({
      for (final field in widget.fields) _nodes[field]!: _errorOf(field),
    })) {
      return;
    }
    _goToNext(context, _flow, widget.step);
  }

  @override
  Widget build(BuildContext context) {
    final last = widget.fields.last;
    return ListenableBuilder(
      listenable: _flow,
      builder: (context, _) => _StepFrame(
        step: widget.step,
        flow: _flow,
        footer: widget.footer,
        onNext: _next,
        fields: [
          if (widget.step == MembershipStep.personal)
            const _Words(
              'What you enter is kept on our server as you type, for 30 days.',
            ),
          for (final field in widget.fields)
            _FocusTarget(
              node: _nodes[field]!,
              child: StratumTextInput(
                controller: _texts[field],
                label: field.label,
                helperText: field.helperText,
                errorText: _errorOf(field),
                keyboardType: field.keyboardType,
                autofillHints: field.autofillHints,
                inputFormatters: field.formatters,
                textInputAction: field == last
                    ? TextInputAction.done
                    : TextInputAction.next,
                onChanged: (text) =>
                    _flow.changePersonal(field.change(_flow.personal, text)),
                onSubmitted: (_) =>
                    field == last ? _next() : _focusInside(_nodes[last]!),
              ),
            ),
        ],
      ),
    );
  }
}

/// Asks for the password, which nothing keeps, and sends the form.
class _ConfirmStep extends StatefulWidget {
  const _ConfirmStep({required this.flow, required this.footer});

  final MembershipFlow flow;
  final Widget? footer;

  @override
  State<_ConfirmStep> createState() => _ConfirmStepState();
}

class _ConfirmStepState extends State<_ConfirmStep> {
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  final _sendFocus = FocusNode();
  bool _showsErrors = false;
  bool _isRefused = false;
  bool _hasFailed = false;

  MembershipFlow get _flow => widget.flow;

  String? get _error {
    if (_isRefused) return 'This password is not right. Enter it again.';
    return _showsErrors ? checkPassword(_password.text) : null;
  }

  @override
  void initState() {
    super.initState();
    _flow.addListener(_follow);
  }

  @override
  void dispose() {
    _flow.removeListener(_follow);
    _password.dispose();
    _passwordFocus.dispose();
    _sendFocus.dispose();
    // The field is gone by now; on the web a hidden form for the browser's
    // autofill would still hold the password.
    TextInput.finishAutofillContext(shouldSave: false);
    super.dispose();
  }

  void _follow() {
    if (!_flow.isLoaded) _password.clear();
  }

  Future<void> _send() async {
    if (_flow.isSending) return;
    setState(() {
      _showsErrors = true;
      _isRefused = false;
      _hasFailed = false;
    });
    if (_focusFirstError({_passwordFocus: _error})) return;
    var isRefused = false;
    var hasFailed = false;
    try {
      await _flow.submit(password: _password.text);
    } on PasswordRefused {
      isRefused = true;
    } on DraftClosed {
      // The form has ended; the router goes to the start page, which says so.
    } on Exception {
      // Never log it: your server client's error may hold the password.
      hasFailed = true;
    } on StateError {
      // The sign-in ended in another tab; the router goes to the start page.
    }
    // The router goes to the start page after an accepted form.
    if (!mounted) return;
    setState(() {
      _isRefused = isRefused;
      _hasFailed = hasFailed;
    });
    if (!isRefused) return;
    _password.clear();
    // The field first has to be drawn as one that takes text: on the web it
    // would else open for reading only, and lose what is typed.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _focusFirstError({_passwordFocus: _error});
  }

  /// Sends again. The button that asked for it goes away, so the focus moves
  /// on to the main one.
  void _retry() {
    _focusInside(_sendFocus);
    unawaited(_send());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _flow,
      builder: (context, _) => _StepFrame(
        step: MembershipStep.confirm,
        flow: _flow,
        footer: widget.footer,
        nextLabel: 'Send application',
        nextFocus: _sendFocus,
        onNext: _send,
        fields: [
          const _Words('Enter your account password to send your application.'),
          _FocusTarget(
            node: _passwordFocus,
            child: StratumTextInput(
              controller: _password,
              label: 'Account password',
              helperText: 'It is never saved',
              errorText: _error,
              obscureText: true,
              // Read-only, not disabled, so it keeps the focus after a failure.
              readOnly: _flow.isSending,
              autofillHints: const [AutofillHints.password],
              onChanged: (_) => setState(() => _isRefused = false),
              onSubmitted: (_) => _send(),
            ),
          ),
          if (_hasFailed)
            StratumAlert(
              feedbackState: FeedbackState.negative,
              title: 'We could not confirm that your application was sent',
              description:
                  'Your answers are kept. Check your connection, then send it '
                  'again. It counts only once.',
              primaryButton: StratumButton(label: 'Retry', onPressed: _retry),
            ),
        ],
      ),
    );
  }
}

// MARK: - Notices

/// Says in words whether the answers are saved.
class _SaveStatus extends StatelessWidget {
  const _SaveStatus({required this.status, required this.onRetry});

  final DraftSaveStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => switch (status) {
    DraftSaveStatus.idle => const _LiveWords(
      'Your answers are saved as you go',
    ),
    DraftSaveStatus.saving => const _LiveWords('Saving'),
    DraftSaveStatus.saved => const _LiveWords('Saved'),
    DraftSaveStatus.failed => StratumInlineAlert(
      feedbackState: FeedbackState.negative,
      // A save may fail while the next step still opens; say it then too.
      announce: true,
      title: 'Not saved',
      description: 'Your latest answers are not kept yet.',
      primaryButton: StratumButton(label: 'Retry', onPressed: onRetry),
    ),
  };
}

/// Says, after a Start over the server did not hear of, that its draft is left.
class _UndeletedDraft extends StatelessWidget {
  const _UndeletedDraft({required this.flow});

  final MembershipFlow flow;

  @override
  Widget build(BuildContext context) => StratumInlineAlert(
    feedbackState: FeedbackState.warning,
    title: 'Not deleted yet',
    description:
        'Your earlier answers are gone from this device, but not from our '
        'server.',
    primaryButton: StratumButton(
      label: 'Retry',
      onPressed: () {
        _Page.focusTitle(context);
        unawaited(flow.retryServerDelete());
      },
    ),
  );
}

/// Stands in for the fields until the saved answers are read, so no new answer
/// replaces one the EndUser has not seen.
class _NotLoaded extends StatelessWidget {
  const _NotLoaded({required this.flow});

  final MembershipFlow flow;

  Future<void> _retry() async {
    try {
      await flow.open();
    } on Exception {
      // The notice comes back.
    }
  }

  @override
  Widget build(BuildContext context) => switch (flow.formState) {
    _FormState.reading => const MembershipReading(),
    _FormState.unread => StratumAlert(
      feedbackState: FeedbackState.negative,
      title: 'Your saved answers could not be read',
      description: 'They are not lost. Check your connection, then try again.',
      primaryButton: StratumButton(label: 'Retry', onPressed: _retry),
    ),
    _FormState.signedOut || _FormState.loaded => const SizedBox.shrink(),
  };
}

/// Says that the saved answers are being read.
class MembershipReading extends StatelessWidget {
  const MembershipReading({super.key});

  static const label = 'Reading your saved answers';

  @override
  Widget build(BuildContext context) =>
      const Center(child: StratumSpinner(label: label, showLabel: true));
}

// MARK: - Page frame

/// A page under a title that stays in view while [children] scroll.
class _Page extends StatefulWidget {
  const _Page({
    required this.title,
    this.step,
    required this.formState,
    this.takesFocusOnReturn = false,
    required this.footer,
    required this.children,
  });

  final String title;

  /// The step to show the place of; null on a page that is not a step.
  final MembershipStep? step;

  /// A change of it replaces the controls, so the title takes the focus.
  final _FormState formState;

  /// Whether the title takes the focus again when a page over it closes.
  final bool takesFocusOnReturn;

  /// Shown below [children]; null shows nothing.
  final Widget? footer;

  final List<Widget> children;

  /// Moves focus to the title, for a button that goes away once it is pressed.
  static void focusTitle(BuildContext context) =>
      context.findAncestorStateOfType<_PageState>()!._titleFocus.requestFocus();

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _titleFocus = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _titleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              // On a phone on its side the keyboard leaves little room, so the
              // title scrolls rather than push the fields out.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight / 2,
                ),
                child: _centered(
                  const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  gap: 8,
                  [
                    if (step != null)
                      _Words(
                        'Step ${step.index + 1} of '
                        '${MembershipStep.values.length}',
                        isQuiet: true,
                      ),
                    _PageTitle(
                      widget.title,
                      focusNode: _titleFocus,
                      formState: widget.formState,
                      takesFocusOnReturn: widget.takesFocusOnReturn,
                    ),
                    if (step != null) _Progress(step: step),
                  ],
                ),
              ),
              Expanded(
                child: _centered(
                  const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gap: 20,
                  [...widget.children, ?widget.footer],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centered(
    EdgeInsets padding,
    List<Widget> children, {
    required double gap,
  }) => ColumnLayout(
    scroll: const Scroll(),
    style: WidgetStyle(width: double.infinity, padding: padding),
    children: [
      ContainerLayout(
        style: const WidgetStyle(maxWidth: _formWidth),
        child: ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: gap,
          children: children,
        ),
      ),
    ],
  );
}

/// The page's title, which takes the focus when its page opens and when the
/// page's controls are replaced, so a screen reader starts there.
class _PageTitle extends StatefulWidget {
  const _PageTitle(
    this.title, {
    required this.focusNode,
    required this.formState,
    required this.takesFocusOnReturn,
  });

  final String title;
  final FocusNode focusNode;
  final _FormState formState;
  final bool takesFocusOnReturn;

  @override
  State<_PageTitle> createState() => _PageTitleState();
}

class _PageTitleState extends State<_PageTitle> {
  bool _isOnTop = false;
  bool _wasOnTop = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    // An alert that closes gives the focus back itself.
    if (isOnTop && !_isOnTop && (!_wasOnTop || widget.takesFocusOnReturn)) {
      _takeFocus();
    }
    _isOnTop = isOnTop;
    _wasOnTop = _wasOnTop || isOnTop;
  }

  @override
  void didUpdateWidget(_PageTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isOnTop && widget.formState != oldWidget.formState) _takeFocus();
  }

  void _takeFocus() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.focusNode.requestFocus();
  });

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Focus(
      focusNode: widget.focusNode,
      child: Text(
        widget.title,
        style: StratumTextStyle.header.s24.semiBold.build(context),
      ),
    ),
  );
}

/// Where [step] stands among the four; a phone shows the marks alone, since
/// the title above names the step.
class _Progress extends StatelessWidget {
  const _Progress({required this.step});

  final MembershipStep step;

  @override
  Widget build(BuildContext context) {
    final showsNames = MediaQuery.sizeOf(context).width >= _formWidth;
    return StratumSteps(
      size: WidgetSize.small,
      style: StratumStepStyle.dot,
      steps: [
        for (final it in MembershipStep.values)
          StratumStep(
            title: showsNames ? it.title : '',
            positionLabel: showsNames
                ? null
                : 'Step ${it.index + 1} of ${MembershipStep.values.length}, '
                      '${it.title}',
            status: it.index < step.index
                ? StratumStepStatus.completed
                : it == step
                ? StratumStepStatus.current
                : StratumStepStatus.incomplete,
          ),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words(this.words, {this.isQuiet = false});

  final String words;
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final style = isQuiet
        ? StratumTextStyle.body.s14.colorSecondary
        : StratumTextStyle.body.s16;
    return Text(words, style: style.build(context));
  }
}

/// Quiet words a screen reader hears when they change.
class _LiveWords extends StatelessWidget {
  const _LiveWords(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: _Words(words, isQuiet: true),
  );
}
