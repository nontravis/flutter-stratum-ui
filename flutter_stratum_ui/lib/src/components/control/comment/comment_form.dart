import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart'
    show clampDouble, defaultTargetPlatform;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/primary_key.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_form_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets the current user write a comment or a reply and post it.
///
/// Draws the Figma CommentForm: a circle avatar beside a text field that
/// starts 96 px tall and grows with its text, with the post button under it.
/// It takes the width its parent gives and posts nothing itself: the app
/// passes the posting state back through [loading] and [errorText]. When
/// [loading] ends with no [errorText], the post is saved: the form clears its
/// field and announces it, and focus stays where it was. A non-null
/// [replyTo] makes it a reply form, with the reply wording and a Cancel
/// button, and fades in when it opens.
///
/// ## Use when
///
/// - A comments block or a reply thread lets the user add a comment or a reply
///
/// ## Don't use when
///
/// - The user edits or reads a comment already posted
/// - The whole comment section is needed
///
/// ## Accessibility
///
/// - Reads the field as a multiline text field named "Comment", or in a reply
///   form "Reply to" the author it answers; [fieldLabel] replaces the name
/// - Tab moves from the field to the post button, then Retry and Cancel; Enter
///   adds a line, Ctrl+Enter, or Cmd+Enter on macOS and iOS, posts, and Esc
///   closes a reply form
/// - Leaves the post button disabled while the text is blank, and runs
///   nothing on a tap or a key while [loading], when the field turns read
///   only and reads Loading after its name and Retry is disabled; under high
///   contrast the post button draws as the neutral filled look, which keeps
///   its label at 4.5:1
/// - A failed post keeps the typed text and shows [errorText] with a glyph,
///   announces it once, and offers Retry; a saved post announces
///   [postedAnnouncement]
/// - Keeps the avatar size at any text scale; the buttons wrap
class StratumCommentForm extends StratumStatefulWidget {
  const new({
    super.key,
    this.controller,
    this.avatar,
    this.replyTo,
    this.placeholder,
    this.submitLabel,
    this.fieldLabel,
    this.errorText,
    this.retryLabel,
    this.cancelLabel,
    this.postedAnnouncement,
    super.disabled,
    super.loading,
    this.onSubmitted,
    this.onCancelled,
    this.onMentionQuery,
    this.customStyle,
  }) : assert(
         placeholder != '',
         'StratumCommentForm.placeholder must not be empty.',
       ),
       assert(
         submitLabel != '',
         'StratumCommentForm.submitLabel must not be empty.',
       ),
       assert(
         fieldLabel != '',
         'StratumCommentForm.fieldLabel must not be empty.',
       ),
       assert(
         errorText != '',
         'StratumCommentForm.errorText must not be empty; pass null for no '
         'error.',
       ),
       assert(
         retryLabel != '',
         'StratumCommentForm.retryLabel must not be empty.',
       ),
       assert(
         cancelLabel != '',
         'StratumCommentForm.cancelLabel must not be empty.',
       ),
       assert(
         postedAnnouncement != '',
         'StratumCommentForm.postedAnnouncement must not be empty.',
       ),
       assert(
         replyTo != '',
         'StratumCommentForm.replyTo must not be empty; pass null for a '
         'top-level form.',
       );

  /// The text the field holds; null makes the form keep its own.
  final TextEditingController? controller;

  /// The picture of the user who writes; null draws the person icon.
  final ImageProvider? avatar;

  /// The author this form answers; non-null makes a reply form: the reply
  /// placeholder and button text, a field a screen reader reads as `Reply to`
  /// that author, and a Cancel button. Must not be empty.
  final String? replyTo;

  /// The text shown in the empty field; null stands for the built-in text of
  /// a comment or a reply. Must not be empty.
  final String? placeholder;

  /// The text of the post button, which a screen reader reads too; null
  /// stands for the built-in `Comment` or `Reply`. Must not be empty.
  final String? submitLabel;

  /// The name a screen reader reads for the field; null stands for the
  /// built-in `Comment`, or `Reply to` [replyTo]. Must not be empty.
  final String? fieldLabel;

  /// The text of a failed post, which makes the form show it under the field
  /// and offer Retry; null shows no error. The typed text stays. Must not be
  /// empty.
  final String? errorText;

  /// The text of the Retry button; null stands for the built-in text. Must
  /// not be empty.
  final String? retryLabel;

  /// The text of the Cancel button of a reply form; null stands for the
  /// built-in text. Must not be empty.
  final String? cancelLabel;

  /// The words a screen reader announces once a post is saved, which is when
  /// [loading] ends in the same update as a null [errorText]; null stands for
  /// the built-in `Comment posted`. Must not be empty. Inside a comments block
  /// the form stays silent: the block announces, through its own
  /// `postedCommentPath` and `postedAnnouncement`.
  final String? postedAnnouncement;

  /// Called with the text as typed when the user posts it by the post button,
  /// by Retry, or by Ctrl+Enter, or Cmd+Enter on macOS and iOS; never while
  /// the text is blank or [loading]. Retry shows only with an [errorText] and
  /// this.
  final ValueChanged<String>? onSubmitted;

  /// Called on a tap of Cancel, or on Esc, in a reply form.
  final VoidCallback? onCancelled;

  /// Called with the name typed after an `@` that starts a word, such as `ja`
  /// for `Hi @ja`, and with an empty name for a bare `@`, each time the name
  /// changes; null makes `@` plain text. The app shows its own list of
  /// matches: the form draws none. It is not called when the mention ends (a
  /// space, the caret moving away, the `@` deleted), so an app that shows a
  /// list passes a [controller] and closes the list from the text and caret it
  /// holds.
  final ValueChanged<String>? onMentionQuery;

  /// This form's own button looks, over the theme's; null draws the
  /// theme's.
  final StratumCommentFormCustomStyle? customStyle;

  @override
  State<StratumCommentForm> createState() => _StratumCommentFormState();
}

class _StratumCommentFormState extends State<StratumCommentForm> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  /// The controller [_onTextChanged] listens to.
  TextEditingController? _listened;

  /// The name the app was last asked about; null when the caret is not in one.
  String? _lastMention;

  bool get _isReply => widget.replyTo != null;

  @override
  void initState() {
    super.initState();
    _listenToController();
  }

  @override
  void didUpdateWidget(StratumCommentForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dropped = oldWidget.controller;
    if (dropped != null && widget.controller == null) {
      final own = _ownController;
      if (own == null) {
        _ownController = TextEditingController.fromValue(dropped.value);
      } else {
        own.value = dropped.value;
      }
    }
    _listenToController();
    if (oldWidget.loading && !widget.loading && widget.errorText == null) {
      _afterFrame(_finishSavedPost);
    }
  }

  @override
  void dispose() {
    _listened?.removeListener(_onTextChanged);
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final motion = conversationMotion(
      context,
      ConversationMoment.replyFormOpen,
    );
    return CallbackShortcuts(
      bindings: {
        if (_isReply) const SingleActivator(LogicalKeyboardKey.escape): _cancel,
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: _isReply ? 0 : 1, end: 1),
        duration: motion.duration,
        curve: motion.curve,
        builder: (context, progress, child) => Opacity(
          opacity: clampDouble(progress, 0, 1),
          alwaysIncludeSemantics: true,
          child: child,
        ),
        child: RowLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: theme.space.sm,
          children: [
            StratumCircleAvatar.decorative(
              image: widget.avatar,
              customSize: _avatarSide,
            ),
            Expanded(child: _body(context, theme, labels)),
          ],
        ),
      ),
    );
  }

  void _listenToController() {
    final current = _controller;
    if (identical(current, _listened)) return;
    _listened?.removeListener(_onTextChanged);
    _listened = current..addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final onMentionQuery = widget.onMentionQuery;
    if (onMentionQuery == null) return;
    final query = _mentionQuery(_controller.value);
    if (query == _lastMention) return;
    _lastMention = query;
    if (query != null) onMentionQuery(query);
  }

  void _afterFrame(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  /// Clears the field of the saved post and announces it; focus stays put.
  void _finishSavedPost() {
    _controller.clear();
    if (CommentsBlockScope.existsAbove(context)) return;
    final text =
        widget.postedAnnouncement ??
        builtInLabelsOf(context).commentPostedAnnouncement;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
  }

  void _submit() {
    final text = _controller.text;
    if (widget.loading || text.trim().isEmpty) return;
    widget.onSubmitted?.call(text);
  }

  void _cancel() => widget.onCancelled?.call();

  Widget _body(BuildContext context, StratumTheme theme, StratumLabels labels) {
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: theme.space.sm,
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              _field(labels, constraints.maxWidth),
        ),
        _actions(theme, labels),
      ],
    );
  }

  /// The name a screen reader reads for the field, with the loading label
  /// after it while the post is in flight.
  String _fieldName(StratumLabels labels) {
    final replyTo = widget.replyTo;
    final name =
        widget.fieldLabel ??
        (replyTo == null ? labels.commentLabel : labels.replyToLabel(replyTo));
    return widget.loading ? '$name, ${labels.loadingLabel}' : name;
  }

  /// Posts on the first press of Ctrl+Enter, or Cmd+Enter on macOS and iOS,
  /// and takes the key repeats of a held chord too: left unhandled, a repeat
  /// reaches the platform text input, which may add a line to the field.
  KeyEventResult _onFieldKey(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.enter) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    final command = primaryIsCommand(defaultTargetPlatform);
    final chord =
        (keys.isControlPressed && !keys.isMetaPressed) ||
        (command && keys.isMetaPressed && !keys.isControlPressed);
    if (!chord || keys.isShiftPressed || keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _submit();
    return KeyEventResult.handled;
  }

  Widget _field(StratumLabels labels, double width) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onFieldKey,
      child: StratumTextArea(
        controller: _controller,
        placeholder:
            widget.placeholder ??
            (_isReply ? labels.replyPlaceholder : labels.commentPlaceholder),
        semanticLabel: _fieldName(labels),
        readOnly: widget.loading,
        errorText: widget.errorText,
        minLines: 1,
        maxLines: _maxLines,
        customWidth: width.isFinite && width > 0 ? width : null,
        customHeight: _fieldMinHeight,
      ),
    );
  }

  Widget _actions(StratumTheme theme, StratumLabels labels) {
    final style = widget.customStyle;
    final showRetry = widget.errorText != null && widget.onSubmitted != null;
    return WrapLayout(
      gap: theme.space.sm,
      runGap: theme.space.xs2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => StratumButton(
            label:
                widget.submitLabel ??
                (_isReply ? labels.replyLabel : labels.commentLabel),
            style: StratumThemeApplication.isHighContrast(context)
                ? StratumButtonStyle.filled
                : StratumButtonStyle.filledBrand,
            disabled: value.text.trim().isEmpty,
            loading: widget.loading,
            customStyle: style?.submitButton,
            onPressed: _submit,
          ),
        ),
        if (showRetry)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => StratumButton(
              label: widget.retryLabel ?? labels.retryLabel,
              disabled: widget.loading || value.text.trim().isEmpty,
              style: StratumButtonStyle.outline,
              customStyle: style?.actionButtons,
              onPressed: _submit,
            ),
          ),
        if (_isReply)
          StratumButton(
            label: widget.cancelLabel ?? labels.cancelLabel,
            style: StratumButtonStyle.ghost,
            customStyle: style?.actionButtons,
            onPressed: _cancel,
          ),
      ],
    );
  }
}

/// The side of the avatar.
const double _avatarSide = 32;

/// The least height of the field, which Figma draws as 96 px.
const double _fieldMinHeight = 96;

/// How many lines the field grows to before its text scrolls inside.
const int _maxLines = 8;

/// A word-start `@` and the name after it, up to the caret: letters, marks,
/// digits, underscore, dot, and hyphen.
final RegExp _mentionPattern = RegExp(
  r'(?:^|\s)@([\p{L}\p{M}\p{N}_.\-]*)$',
  unicode: true,
);

/// The name typed after the `@` the caret sits in, or null outside one.
String? _mentionQuery(TextEditingValue value) {
  final caret = value.selection.baseOffset;
  final end = caret < 0 || caret > value.text.length
      ? value.text.length
      : caret;
  return _mentionPattern.firstMatch(value.text.substring(0, end))?.group(1);
}
