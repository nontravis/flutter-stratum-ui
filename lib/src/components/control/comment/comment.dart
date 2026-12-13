import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/date_words.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows one user's posted comment with its author, time, body, like and
/// dislike counts, and a Reply action.
///
/// Draws the Figma Comment at the [level] of its reply depth: the avatar and
/// the content side by side, indented from the start by 0, 44, or 88 px, which
/// mirrors in right-to-left. It takes the width its parent gives and keeps one
/// piece of state, whether the body is open for editing: the counts and the
/// pressed like or dislike follow [comment], which the app passes back after
/// each press. The time reads in the month names and clock of the locale, such
/// as "February 19, 7:37 AM".
///
/// ## Use when
///
/// - A list or a reply thread shows one comment, or a notification preview
///   shows one highlighted comment
///
/// ## Don't use when
///
/// - The user writes a comment or a reply
///
/// ## Accessibility
///
/// - Reads the author as a heading, then the time, the body, and the actions
/// - Reads each reaction button as a toggle button named by its author and
///   count, such as "Like Jane Cooper's comment, 324 likes"; [likeLabel] and
///   [dislikeLabel] replace that name and take the author and the count
/// - A pressed like or dislike shows a filled icon and a highlighted comment
///   shows a text label, never color alone
/// - Edit, on an own comment with an [onEditSubmitted], turns the body into a
///   multiline field named "Comment" ([editFieldLabel] replaces the name) with
///   focus in it, and Save and Cancel
///   replace the actions; Esc, from anywhere in the comment, and Cancel close
///   the field, and Save, Cancel, and Esc return focus to Edit; Save is
///   disabled while the text is blank or equals the body, and a sliver keeps
///   the comment built while its field is open
/// - Wraps the text and the action row at any text scale; the avatar keeps its
///   size
///
/// Editing needs an `Overlay` above the comment, which `WidgetsApp` gives.
class StratumComment extends StratumStatefulWidget {
  const new({
    super.key,
    required this.comment,
    this.level = StratumCommentLevel.first,
    this.replyToAuthor,
    this.showActions = true,
    this.showLike = true,
    this.showDislike = true,
    this.showReply = true,
    this.likeLabel,
    this.dislikeLabel,
    this.replyLabel,
    this.editLabel,
    this.deleteLabel,
    this.saveLabel,
    this.cancelLabel,
    this.editFieldLabel,
    this.editedLabel,
    this.highlightLabel,
    this.replyToLabel,
    this.onLikePressed,
    this.onDislikePressed,
    this.onReplyPressed,
    this.onEditSubmitted,
    this.onDeletePressed,
    this.customStyle,
  }) : assert(replyLabel != '', 'StratumComment.replyLabel must not be empty.'),
       assert(editLabel != '', 'StratumComment.editLabel must not be empty.'),
       assert(
         deleteLabel != '',
         'StratumComment.deleteLabel must not be empty.',
       ),
       assert(saveLabel != '', 'StratumComment.saveLabel must not be empty.'),
       assert(
         cancelLabel != '',
         'StratumComment.cancelLabel must not be empty.',
       ),
       assert(
         editFieldLabel != '',
         'StratumComment.editFieldLabel must not be empty.',
       ),
       assert(
         editedLabel != '',
         'StratumComment.editedLabel must not be empty.',
       ),
       assert(
         highlightLabel != '',
         'StratumComment.highlightLabel must not be empty.',
       ),
       assert(
         replyToAuthor != '',
         'StratumComment.replyToAuthor must not be empty.',
       );

  /// The comment to draw: its author, time, body, counts, and own reaction.
  final StratumCommentData comment;

  /// The reply depth, which sets the indent from the start.
  final StratumCommentLevel level;

  /// The author of the comment this one answers; a screen reader reads it
  /// after this comment's author, such as `Reply to Jane Cooper`. Null adds
  /// nothing. Must not be empty.
  final String? replyToAuthor;

  /// Whether the action row shows; false hides every action below.
  final bool showActions;

  /// Whether the like button and its count show.
  final bool showLike;

  /// Whether the dislike button and its count show.
  final bool showDislike;

  /// Whether the Reply button shows.
  final bool showReply;

  /// The name a screen reader reads for the like button, from the author
  /// and the like count; null stands for the built-in name.
  final String Function(String author, int count)? likeLabel;

  /// The name a screen reader reads for the dislike button, from the author
  /// and the dislike count; null stands for the built-in name.
  final String Function(String author, int count)? dislikeLabel;

  /// The text of the Reply button, which a screen reader reads too; null
  /// stands for the built-in text. Must not be empty.
  final String? replyLabel;

  /// The text of the Edit button of an own comment; null stands for the
  /// built-in text. Must not be empty.
  final String? editLabel;

  /// The text of the Delete button of an own comment; null stands for the
  /// built-in text. Must not be empty.
  final String? deleteLabel;

  /// The text of the Save button of the edit field; null stands for the
  /// built-in text. Must not be empty.
  final String? saveLabel;

  /// The text of the Cancel button of the edit field; null stands for the
  /// built-in text. Must not be empty.
  final String? cancelLabel;

  /// The name a screen reader reads for the edit field; null stands for the
  /// built-in `Comment`. Must not be empty.
  final String? editFieldLabel;

  /// The word beside the time of an edited comment; null stands for the
  /// built-in word. Must not be empty.
  final String? editedLabel;

  /// The label of a highlighted comment; null stands for the built-in
  /// text. Must not be empty.
  final String? highlightLabel;

  /// The words a screen reader reads after the author for a reply, from the
  /// author it answers; null stands for the built-in `Reply to` words.
  final String Function(String author)? replyToLabel;

  /// Runs on a tap of the like button; the app passes the changed [comment]
  /// back.
  final VoidCallback? onLikePressed;

  /// Runs on a tap of the dislike button; the app passes the changed
  /// [comment] back.
  final VoidCallback? onDislikePressed;

  /// Runs on a tap of the Reply button.
  final VoidCallback? onReplyPressed;

  /// Runs with the new text as typed, spaces and line breaks around it
  /// included, on a tap of Save in the edit field; Save is off while the
  /// trimmed text is empty or equals the trimmed body. The app passes the
  /// changed [comment] back, with `edited` set. An own comment shows Edit only
  /// when this is set.
  final ValueChanged<String>? onEditSubmitted;

  /// Runs on a tap of Delete; an own comment shows Delete only when this is
  /// set.
  final VoidCallback? onDeletePressed;

  /// This comment's own text colors, over the theme's; null draws the
  /// theme's.
  final StratumCommentCustomStyle? customStyle;

  @override
  State<StratumComment> createState() => _StratumCommentState();
}

class _StratumCommentState extends State<StratumComment>
    with AutomaticKeepAliveClientMixin<StratumComment> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _fieldNode = FocusNode(debugLabel: 'StratumComment.field');
  final FocusNode _editNode = FocusNode(debugLabel: 'StratumComment.edit');

  /// Whether the body is open as a field; local, since the text is not the
  /// app's yet.
  bool _editing = false;

  /// A sliver keeps the comment built while its field is open, so a draft the
  /// user scrolled away from is not lost.
  @override
  bool get wantKeepAlive => _editing;

  StratumCommentData get _comment => widget.comment;

  bool get _showDelete => _comment.isOwn && widget.onDeletePressed != null;

  bool get _showEdit => _comment.isOwn && widget.onEditSubmitted != null;

  bool get _hasAnyAction =>
      widget.showLike ||
      widget.showDislike ||
      widget.showReply ||
      _showEdit ||
      _showDelete;

  @override
  void didUpdateWidget(StratumComment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_editing && (oldWidget.comment.id != _comment.id || !_showEdit)) {
      _editing = false;
      _afterBuild(updateKeepAlive);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _fieldNode.dispose();
    _editNode.dispose();
    super.dispose();
  }

  void _afterBuild(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  void _startEdit() {
    _controller.value = TextEditingValue(
      text: _comment.body,
      selection: TextSelection.collapsed(offset: _comment.body.length),
    );
    setState(() => _editing = true);
    updateKeepAlive();
    _afterBuild(_fieldNode.requestFocus);
  }

  void _stopEdit() {
    setState(() => _editing = false);
    updateKeepAlive();
    _afterBuild(_editNode.requestFocus);
  }

  void _save() {
    widget.onEditSubmitted!(_controller.text);
    _stopEdit();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = StratumTheme.of(context);
    return ContainerLayout(
      style: WidgetStyle(
        padding: SpaceDirectional.insetOnly(start: _indentOf(widget.level)),
      ),
      child: _highlighted(
        theme,
        RowLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: theme.space.sm,
          children: [
            ContainerLayout(
              style: WidgetStyle(padding: SpaceDirectional.insetOnly(top: 4)),
              child: StratumCircleAvatar.decorative(
                name: _comment.author,
                image: _comment.avatar,
                customSize: _avatarSide,
              ),
            ),
            Expanded(child: _content(context, theme)),
          ],
        ),
      ),
    );
  }

  /// [row] on the subtle brand fill of a selected surface when the comment is
  /// highlighted; the text label stays the cue that needs no color.
  Widget _highlighted(StratumTheme theme, Widget row) {
    if (!_comment.highlighted) return row;
    final outset = -theme.space.sm;
    return StackLayout(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        PositionedDirectional(
          start: outset,
          end: outset,
          top: outset,
          bottom: outset,
          child: IgnorePointer(
            child: ContainerLayout(
              style: WidgetStyle(
                backgroundColor: theme.color.background.subtle.brand,
                borderRadius: BorderRadius.circular(theme.radius.md),
              ),
            ),
          ),
        ),
        row,
      ],
    );
  }

  Widget _content(BuildContext context, StratumTheme theme) {
    final labels = builtInLabelsOf(context);
    final showRow = widget.showActions && _hasAnyAction;
    final column = ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: theme.space.xs2,
      children: [
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: theme.space.xs2,
          children: [
            _nameAndDate(context, theme, labels),
            if (_editing)
              _editField(labels)
            else
              Text(
                _comment.body,
                style: _ink(
                  StratumTextStyle.paragraph.s14.regular,
                  context,
                  widget.customStyle?.bodyColor,
                ),
              ),
          ],
        ),
        if (_editing)
          _editActions(context, theme, labels)
        else if (showRow)
          _actions(context, theme, labels),
      ],
    );
    if (!_editing) return column;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _stopEdit},
      child: column,
    );
  }

  Widget _nameAndDate(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final edited = _comment.edited
        ? ' $_timeJoiner ${widget.editedLabel ?? labels.editedLabel}'
        : '';
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _author(context, labels),
        Text(
          '${_timeLabel(_comment.time.toLocal(), builtInLocaleOf(context))}'
          '$edited',
          style: StratumTextStyle.body.s12.regular.colorSecondary
              .build(context)
              .copyWith(color: _timeColor(context, theme)),
        ),
        if (_comment.highlighted)
          Text(
            widget.highlightLabel ?? labels.highlightedLabel,
            style: StratumTextStyle.body.s12.semiBold
                .build(context)
                .copyWith(color: theme.color.text.color.brand),
          ),
      ],
    );
  }

  Widget _author(BuildContext context, StratumLabels labels) {
    final text = Text(
      _comment.author,
      style: _ink(
        StratumTextStyle.body.s14.semiBold,
        context,
        widget.customStyle?.authorColor,
      ),
    );
    final replyTo = widget.replyToAuthor;
    if (replyTo == null) return Semantics(header: true, child: text);
    final answer = (widget.replyToLabel ?? labels.replyToLabel)(replyTo);
    return Semantics(
      header: true,
      label: '${_comment.author}, $answer',
      excludeSemantics: true,
      child: text,
    );
  }

  /// The time line color: the custom one, else the theme's secondary text
  /// color at the half opacity Figma draws, and the primary text color under
  /// high contrast or on the highlight fill, where that half opacity misses
  /// the contrast ratio.
  Color? _timeColor(BuildContext context, StratumTheme theme) {
    final custom = widget.customStyle?.timeColor;
    if (custom != null) return custom;
    final text = theme.color.text.defaults;
    return StratumThemeApplication.isHighContrast(context) ||
            _comment.highlighted
        ? text.primary
        : _fade(text.secondary, 0.5);
  }

  Widget _editField(StratumLabels labels) {
    return LayoutBuilder(
      builder: (context, constraints) => StratumTextArea(
        controller: _controller,
        focusNode: _fieldNode,
        semanticLabel: widget.editFieldLabel ?? labels.commentLabel,
        minLines: 1,
        maxLines: _maxEditLines,
        customWidth: constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : null,
        customHeight: _fieldMinHeight,
      ),
    );
  }

  Widget _editActions(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    return WrapLayout(
      gap: theme.space.sm,
      runGap: theme.space.xs2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => StratumButton(
            label: widget.saveLabel ?? labels.saveLabel,
            style: StratumThemeApplication.isHighContrast(context)
                ? StratumButtonStyle.filled
                : StratumButtonStyle.filledBrand,
            disabled:
                value.text.trim().isEmpty ||
                value.text.trim() == _comment.body.trim(),
            onPressed: _save,
          ),
        ),
        StratumButton(
          label: widget.cancelLabel ?? labels.cancelLabel,
          style: StratumButtonStyle.ghost,
          onPressed: _stopEdit,
        ),
      ],
    );
  }

  Widget _actions(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final author = _comment.author;
    return WrapLayout(
      gap: theme.space.sm,
      runGap: theme.space.xs2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.showLike)
          _reaction(
            context,
            active: _comment.ownReaction == StratumCommentReaction.like,
            icon: PhosphorIconsRegular.thumbsUp,
            activeIcon: PhosphorIconsFill.thumbsUp,
            count: _comment.likeCount,
            semanticLabel: (widget.likeLabel ?? labels.likeCommentLabel)(
              author,
              _comment.likeCount,
            ),
            onPressed: widget.onLikePressed,
          ),
        if (widget.showDislike)
          _reaction(
            context,
            active: _comment.ownReaction == StratumCommentReaction.dislike,
            icon: PhosphorIconsRegular.thumbsDown,
            activeIcon: PhosphorIconsFill.thumbsDown,
            count: _comment.dislikeCount,
            semanticLabel: (widget.dislikeLabel ?? labels.dislikeCommentLabel)(
              author,
              _comment.dislikeCount,
            ),
            onPressed: widget.onDislikePressed,
          ),
        if (widget.showReply)
          _textButton(
            widget.replyLabel ?? labels.replyLabel,
            widget.onReplyPressed,
          ),
        if (_showEdit)
          ButtonFocusNode(
            focusNode: _editNode,
            child: _textButton(
              widget.editLabel ?? labels.editLabel,
              _startEdit,
            ),
          ),
        if (_showDelete)
          _textButton(
            widget.deleteLabel ?? labels.deleteLabel,
            widget.onDeletePressed,
          ),
      ],
    );
  }

  Widget _reaction(
    BuildContext context, {
    required bool active,
    required IconData icon,
    required IconData activeIcon,
    required int count,
    required String semanticLabel,
    required VoidCallback? onPressed,
  }) {
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        MergeSemantics(
          child: Semantics(
            toggled: active,
            child: StratumIconButton(
              icon: active ? activeIcon : icon,
              semanticLabel: semanticLabel,
              style: StratumButtonStyle.ghost,
              size: WidgetSize.small,
              onPressed: onPressed,
            ),
          ),
        ),
        ExcludeSemantics(
          child: Text(
            '$count',
            style: _ink(StratumTextStyle.body.s14.regular, context),
          ),
        ),
      ],
    );
  }

  Widget _textButton(String label, VoidCallback? onPressed) => StratumButton(
    label: label,
    style: StratumButtonStyle.ghost,
    size: WidgetSize.small,
    onPressed: onPressed,
  );

  TextStyle _ink(
    StratumTextStyle style,
    BuildContext context, [
    Color? custom,
  ]) {
    final built = style.colorPrimary.build(context);
    return built.copyWith(color: custom ?? _fade(built.color, _inkOpacity));
  }

  Color? _fade(Color? color, double opacity) =>
      color?.withValues(alpha: opacity);
}

/// The side of the avatar.
const double _avatarSide = 32;

/// The least height of the edit field, which Figma draws as 96 px for the
/// comment form's field.
const double _fieldMinHeight = 96;

/// How many lines the edit field grows to before its text scrolls inside.
const int _maxEditLines = 8;

/// The opacity of the author, body, and count over their theme color.
const double _inkOpacity = 0.8;

/// The text between the time and the edited word.
const String _timeJoiner = '·';

/// The indent from the start of [level].
double _indentOf(StratumCommentLevel level) => switch (level) {
  StratumCommentLevel.first => 0,
  StratumCommentLevel.second => 44,
  StratumCommentLevel.third => 88,
};

/// The month, day, and clock time of [time] in [locale]'s format, such as
/// "February 19, 7:37 AM"; a locale the date data lacks reads English.
String _timeLabel(DateTime time, Locale locale) {
  final tag = dateTagOf(locale);
  return DateFormat.MMMMd(tag)
      .addPattern(DateFormat.jm(tag).pattern, ', ')
      .format(time);
}
