import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble, listEquals;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/comment_row_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/comment_row_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_sort.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comments_block_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the whole comment section of a page: the count, the comments with
/// their replies, and the box to post a new comment.
///
/// Draws the Figma CommentsBlock as one column at the width its parent gives:
/// the count header, then each comment of [comments] followed by its replies
/// at the indent of their depth, then the "Load more comments" button, then
/// [form]. It is not a scroll view: it sits in the page's own scroll, builds
/// every row at once, and fades in a comment that [comments] adds. Replies nest
/// to any depth, and a reply deeper than the third level draws at the third.
/// When the page's own lazy list scrolls the whole block off screen, the block
/// is torn down and a draft in a form that has no `controller` is lost; pass
/// the form a controller the app keeps, or use [StratumSliverCommentsBlock],
/// which keeps its forms built. A long thread, or one that grows by pages,
/// takes [StratumSliverCommentsBlock] in a `CustomScrollView`, which builds
/// only the rows on screen.
///
/// ## Use when
///
/// - A post, article, or item detail page shows its whole comment section
///
/// ## Don't use when
///
/// - Only the box to write a new comment is needed; use `StratumCommentForm`
/// - Only one posted comment is needed; use `StratumComment`
/// - The comments are read-only with no box to post
///
/// ## Accessibility
///
/// - Tab follows the on-screen order: each comment from the top, its replies,
///   then the form; every part keeps its own keys
/// - A [replyFormBuilder] form opens right under its comment with focus in
///   its field; closing it returns focus to the button that opened it
/// - Each reply reads whom it answers when the default comment draws it; a
///   [commentBuilder] that draws a `StratumComment` passes the author it gets
///   on as `replyToAuthor`
/// - A new comment fades in, and shows at once under reduced motion
/// - Wraps the count header and the controls at any text scale
class StratumCommentsBlock extends StratumStatefulWidget
    implements _CommentsProps {
  const new({
    super.key,
    required this.comments,
    required this.form,
    this.totalCount,
    this.sort,
    this.countLabel,
    this.emptyLabel,
    this.loadMoreLabel,
    this.showMoreRepliesLabel,
    this.replyingToPath,
    this.postedCommentPath,
    this.postedAnnouncement,
    this.commentBuilder,
    this.replyFormBuilder,
    this.sortControlBuilder,
    this.onSortChanged,
    this.onLoadMore,
    this.onLoadMoreReplies,
    this.customStyle,
  }) : assert(
         totalCount == null || totalCount >= 0,
         'StratumCommentsBlock.totalCount must not be negative.',
       ),
       assert(
         emptyLabel != '',
         'StratumCommentsBlock.emptyLabel must not be empty.',
       ),
       assert(
         loadMoreLabel != '',
         'StratumCommentsBlock.loadMoreLabel must not be empty.',
       ),
       assert(
         postedAnnouncement != '',
         'StratumCommentsBlock.postedAnnouncement must not be empty.',
       );

  /// The comments to list, in the order to show them; each carries its own
  /// replies, oldest first. Each id must be unique among its siblings, which a
  /// debug build asserts, and must stay the same while the comment is listed:
  /// a changed id is a new comment, which fades in and loses its edit state.
  @override
  final List<StratumCommentData> comments;

  /// The box to post a new comment, drawn under the list; a
  /// `StratumCommentForm`.
  @override
  final Widget form;

  /// How many comments the thread holds in all, loaded or not, which the
  /// count header reads; null counts the comments and replies [comments]
  /// holds, and the hidden replies they name. Must not be negative.
  @override
  final int? totalCount;

  /// The order [comments] is in now, which [sortControlBuilder] gets back;
  /// null when the app leaves the order unnamed.
  @override
  final StratumCommentSort? sort;

  /// The text of the count header, from the number of comments; null stands
  /// for the built-in text, such as "5 comments".
  @override
  final String Function(int count)? countLabel;

  /// The text shown while the thread holds no comment; null stands for the
  /// built-in text. Must not be empty.
  @override
  final String? emptyLabel;

  /// The text of the button that loads more comments; null stands for the
  /// built-in text. Must not be empty.
  @override
  final String? loadMoreLabel;

  /// The text of the button that shows the hidden replies of a comment, from
  /// their number; null stands for the built-in text, such as "Show 3 more
  /// replies".
  @override
  final String Function(int hidden)? showMoreRepliesLabel;

  /// The ids from the page down to the comment a reply form is open under:
  /// the id of a comment on the page, then of its reply, and so on, so two
  /// parents that each hold a child of the same id stay apart. A comment on
  /// the page is a path of one id. Null opens no form. The form shows only
  /// with a [replyFormBuilder].
  @override
  final List<String>? replyingToPath;

  /// The id path, as [replyingToPath] names it, of the comment the app has
  /// just saved; a change to a new non-null path makes the block announce it
  /// once, so a screen reader hears that the post landed even when the reply
  /// form closed in the same update. Null announces nothing; the same path
  /// again announces nothing. The forms inside the block stay silent.
  @override
  final List<String>? postedCommentPath;

  /// The words announced for [postedCommentPath]; null stands for the built-in
  /// `Comment posted`. Must not be empty.
  @override
  final String? postedAnnouncement;

  /// Draws one comment at its [StratumCommentLevel]; null draws a read-only
  /// `StratumComment` with no action row. An app wires the comment's
  /// callbacks here. The fourth argument is the author the comment answers,
  /// null for a comment on the page; pass it on as `replyToAuthor`.
  @override
  final Widget Function(
    BuildContext context,
    StratumCommentData comment,
    StratumCommentLevel level,
    String? replyToAuthor,
  )?
  commentBuilder;

  /// Draws the reply form under the comment [replyingToPath] names.
  @override
  final Widget Function(BuildContext context, StratumCommentData comment)?
  replyFormBuilder;

  /// Draws the control that picks the order of [comments], beside the count
  /// header; it shows only with [onSortChanged]. It gets the order [sort]
  /// names and the callback that reports a pick.
  @override
  final Widget Function(
    BuildContext context,
    StratumCommentSort? current,
    ValueChanged<StratumCommentSort> onPick,
  )?
  sortControlBuilder;

  /// Called with the order the user picks in the control [sortControlBuilder]
  /// draws; the app sorts and passes [comments] back.
  @override
  final ValueChanged<StratumCommentSort>? onSortChanged;

  /// Called on a tap of "Load more comments", which shows only when this is
  /// set and [totalCount] is null or above the comments, replies, and hidden
  /// replies [comments] holds.
  @override
  final VoidCallback? onLoadMore;

  /// Called with the comment whose hidden replies the user asks for; the
  /// button shows only when this is set and the comment has hidden replies.
  @override
  final ValueChanged<StratumCommentData>? onLoadMoreReplies;

  /// This block's own text colors, over the theme's; null draws the theme's.
  @override
  final StratumCommentsBlockCustomStyle? customStyle;

  @override
  State<StratumCommentsBlock> createState() => _StratumCommentsBlockState();
}

/// The comment section of a page as a sliver, for a `CustomScrollView`.
///
/// Takes the props of [StratumCommentsBlock] and draws the same rows: the
/// count header, each comment with its replies, the reply form, the Show more
/// replies and Load more comments buttons, then the form. It builds only the
/// rows on screen, so a thread of hundreds of comments, or one that grows by
/// pages, stays cheap to scroll.
///
/// ## Use when
///
/// - A page scrolls as a `CustomScrollView` and the comment thread is long
///
/// ## Don't use when
///
/// - The thread is short or sits in a box of its own; use
///   [StratumCommentsBlock]
class StratumSliverCommentsBlock extends StatefulWidget
    implements _CommentsProps {
  const new({
    super.key,
    required this.comments,
    required this.form,
    this.totalCount,
    this.sort,
    this.countLabel,
    this.emptyLabel,
    this.loadMoreLabel,
    this.showMoreRepliesLabel,
    this.replyingToPath,
    this.postedCommentPath,
    this.postedAnnouncement,
    this.commentBuilder,
    this.replyFormBuilder,
    this.sortControlBuilder,
    this.onSortChanged,
    this.onLoadMore,
    this.onLoadMoreReplies,
    this.customStyle,
  }) : assert(
         totalCount == null || totalCount >= 0,
         'StratumSliverCommentsBlock.totalCount must not be negative.',
       ),
       assert(
         emptyLabel != '',
         'StratumSliverCommentsBlock.emptyLabel must not be empty.',
       ),
       assert(
         loadMoreLabel != '',
         'StratumSliverCommentsBlock.loadMoreLabel must not be empty.',
       ),
       assert(
         postedAnnouncement != '',
         'StratumSliverCommentsBlock.postedAnnouncement must not be empty.',
       );

  /// The comments to list; see [StratumCommentsBlock.comments].
  @override
  final List<StratumCommentData> comments;

  /// The box to post a new comment; see [StratumCommentsBlock.form].
  @override
  final Widget form;

  /// How many comments the thread holds in all; see
  /// [StratumCommentsBlock.totalCount].
  @override
  final int? totalCount;

  /// The order [comments] is in now; see [StratumCommentsBlock.sort].
  @override
  final StratumCommentSort? sort;

  /// The text of the count header; see [StratumCommentsBlock.countLabel].
  @override
  final String Function(int count)? countLabel;

  /// The text shown while the thread is empty; see
  /// [StratumCommentsBlock.emptyLabel].
  @override
  final String? emptyLabel;

  /// The text of the Load more comments button; see
  /// [StratumCommentsBlock.loadMoreLabel].
  @override
  final String? loadMoreLabel;

  /// The text of the Show more replies button; see
  /// [StratumCommentsBlock.showMoreRepliesLabel].
  @override
  final String Function(int hidden)? showMoreRepliesLabel;

  /// The comment a reply form is open under; see
  /// [StratumCommentsBlock.replyingToPath].
  @override
  final List<String>? replyingToPath;

  /// The comment the app has just saved; see
  /// [StratumCommentsBlock.postedCommentPath].
  @override
  final List<String>? postedCommentPath;

  /// The words announced for a saved comment; see
  /// [StratumCommentsBlock.postedAnnouncement].
  @override
  final String? postedAnnouncement;

  /// Draws one comment; see [StratumCommentsBlock.commentBuilder].
  @override
  final Widget Function(
    BuildContext context,
    StratumCommentData comment,
    StratumCommentLevel level,
    String? replyToAuthor,
  )?
  commentBuilder;

  /// Draws the reply form; see [StratumCommentsBlock.replyFormBuilder].
  @override
  final Widget Function(BuildContext context, StratumCommentData comment)?
  replyFormBuilder;

  /// Draws the sort control; see [StratumCommentsBlock.sortControlBuilder].
  @override
  final Widget Function(
    BuildContext context,
    StratumCommentSort? current,
    ValueChanged<StratumCommentSort> onPick,
  )?
  sortControlBuilder;

  /// Called with the order the user picks; see
  /// [StratumCommentsBlock.onSortChanged].
  @override
  final ValueChanged<StratumCommentSort>? onSortChanged;

  /// Called on a tap of Load more comments; see
  /// [StratumCommentsBlock.onLoadMore].
  @override
  final VoidCallback? onLoadMore;

  /// Called to load the hidden replies of a comment; see
  /// [StratumCommentsBlock.onLoadMoreReplies].
  @override
  final ValueChanged<StratumCommentData>? onLoadMoreReplies;

  /// This block's own text colors; see [StratumCommentsBlock.customStyle].
  @override
  final StratumCommentsBlockCustomStyle? customStyle;

  @override
  State<StratumSliverCommentsBlock> createState() =>
      _StratumSliverCommentsBlockState();
}

class _StratumCommentsBlockState extends State<StratumCommentsBlock>
    with _CommentsThread<StratumCommentsBlock> {
  @override
  _CommentsProps get _props => widget;

  @override
  bool get _keepsFormsAlive => false;

  @override
  Widget build(BuildContext context) => CommentsBlockScope(
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [for (final row in _rows) _rowWidget(context, row)],
    ),
  );
}

class _StratumSliverCommentsBlockState extends State<StratumSliverCommentsBlock>
    with _CommentsThread<StratumSliverCommentsBlock> {
  @override
  _CommentsProps get _props => widget;

  @override
  bool get _keepsFormsAlive => true;

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final indexOfKey = {
      for (var index = 0; index < rows.length; index++) rows[index].key: index,
    };
    return CommentsBlockScope(
      child: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _rowWidget(context, rows[index]),
          childCount: rows.length,
          findChildIndexCallback: (key) => indexOfKey[key],
        ),
      ),
    );
  }
}

/// What the box and the sliver form take, so one row builder serves both.
abstract interface class _CommentsProps {
  List<StratumCommentData> get comments;
  Widget get form;
  int? get totalCount;
  StratumCommentSort? get sort;
  String Function(int count)? get countLabel;
  String? get emptyLabel;
  String? get loadMoreLabel;
  String Function(int hidden)? get showMoreRepliesLabel;
  List<String>? get replyingToPath;
  List<String>? get postedCommentPath;
  String? get postedAnnouncement;
  Widget Function(
    BuildContext,
    StratumCommentData,
    StratumCommentLevel,
    String?,
  )?
  get commentBuilder;
  Widget Function(BuildContext, StratumCommentData)? get replyFormBuilder;
  Widget Function(
    BuildContext,
    StratumCommentSort?,
    ValueChanged<StratumCommentSort>,
  )?
  get sortControlBuilder;
  ValueChanged<StratumCommentSort>? get onSortChanged;
  VoidCallback? get onLoadMore;
  ValueChanged<StratumCommentData>? get onLoadMoreReplies;
  StratumCommentsBlockCustomStyle? get customStyle;
}

/// The one row model and row builder of the box and the sliver form, and the
/// fade-in and focus rules of the thread.
mixin _CommentsThread<W extends StatefulWidget> on State<W> {
  _CommentsProps get _props;

  final FocusNode _formNode = FocusNode(
    debugLabel: 'StratumCommentsBlock.form',
    canRequestFocus: false,
    skipTraversal: true,
  );

  late List<_Row> _rows;

  /// The comment keys the thread drew last, so a key that is not in it is
  /// new; it holds only the current ones.
  Set<ValueKey<CommentRowKey>> _seen = const {};

  /// The comment keys that appeared with the last update, which fade in.
  Set<ValueKey<CommentRowKey>> _fresh = const {};

  /// The node that takes focus back when the open reply form closes: the
  /// control a pointer pressed to open it, else the node that held focus as
  /// it opened; null hands focus to the enclosing scope.
  FocusNode? _returnTo;

  /// The innermost control under the pointer of the press in progress, kept
  /// until the frame after the pointer lifts, so only a form that press opens
  /// returns focus to it; null between presses.
  FocusNode? _pressed;

  /// Whether the form and an open reply form stay built while a sliver
  /// scrolls them off screen; a box keeps every row anyway.
  bool get _keepsFormsAlive;

  @override
  void initState() {
    super.initState();
    _rows = _rowsOf(_props);
    _seen = _commentKeysOf(_rows);
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rows = _rowsOf(_props);
    final paths = _commentKeysOf(_rows);
    _fresh = paths.difference(_seen);
    _seen = paths;
    if (_fresh.isNotEmpty) _afterBuild(() => _fresh = const {});
    final posted = _props.postedCommentPath;
    if (posted != null &&
        !listEquals(posted, (oldWidget as _CommentsProps).postedCommentPath)) {
      _afterBuild(_announcePosted);
    }
    final before = (oldWidget as _CommentsProps).replyingToPath;
    final after = _props.replyingToPath;
    if (listEquals(before, after)) return;
    if (after != null) {
      _returnTo =
          _pressed ??
          (_formNode.hasFocus ? null : FocusManager.instance.primaryFocus);
      _pressed = null;
      _afterBuild(_focusForm);
    } else if (_formNode.hasFocus) {
      _moveFocusOutOfForm();
    } else {
      _returnTo = null;
    }
  }

  @override
  void dispose() {
    _formNode.dispose();
    super.dispose();
  }

  void _afterBuild(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  void _announcePosted() {
    final text =
        _props.postedAnnouncement ??
        builtInLabelsOf(context).commentPostedAnnouncement;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
  }

  void _focusForm() {
    final field = _formNode.traversalDescendants.where(_isInsideField);
    field.firstOrNull?.requestFocus();
  }

  /// Moves focus out of the closing form: back to the node saved when it
  /// opened, else to the enclosing scope, so focus never falls back on a
  /// control that held it before an earlier form.
  void _moveFocusOutOfForm() {
    final target = _returnTo;
    _returnTo = null;
    if (target == null || !_takesFocus(target)) {
      _formNode.unfocus();
      return;
    }
    _afterBuild(() {
      if (_takesFocus(target)) target.requestFocus();
    });
  }

  /// Saves the innermost focusable control of [row] under [position], the
  /// one a pointer goes down on.
  void _press(FocusNode row, Offset position) {
    // A node's descendants come before it, so the first hit is the innermost.
    _pressed = row.traversalDescendants
        .where((node) => node.rect.contains(position))
        .firstOrNull;
  }

  /// Forgets the press after the frame its tap may open a form in.
  void _endPress() {
    _afterBuild(() => _pressed = null);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Widget _rowWidget(BuildContext context, _Row row) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final before = row.before;
    final gap = before == null
        ? 0.0
        : row.kind.inThread && before.inThread
        ? theme.space.md
        : theme.space.xl;
    return _Entrance(
      key: row.key,
      animates: row.kind == CommentRowKind.comment && _fresh.contains(row.key),
      child: ContainerLayout(
        style: WidgetStyle(padding: EdgeInsets.only(top: gap)),
        child: switch (row.kind) {
          CommentRowKind.header => _header(context, theme, labels, row.total),
          CommentRowKind.empty => _emptyText(context, labels),
          CommentRowKind.comment => _comment(context, row),
          CommentRowKind.replyForm => _kept(_replyForm(context, row)),
          CommentRowKind.showMore => _showMore(labels, row),
          CommentRowKind.loadMore => _loadMore(labels),
          CommentRowKind.form => _kept(_props.form),
        },
      ),
    );
  }

  Widget _kept(Widget child) =>
      _keepsFormsAlive ? _KeepAlive(child: child) : child;

  Widget _header(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
    int total,
  ) {
    final sortControl = _props.sortControlBuilder;
    final onSortChanged = _props.onSortChanged;
    return WrapLayout(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      gap: theme.space.sm,
      runGap: theme.space.xs2,
      children: [
        Text(
          (_props.countLabel ?? labels.commentCountLabel)(total),
          style: _ink(
            StratumTextStyle.header.s24,
            context,
            _props.customStyle?.countColor,
          ),
        ),
        if (sortControl != null && onSortChanged != null)
          sortControl(context, _props.sort, onSortChanged),
      ],
    );
  }

  Widget _emptyText(BuildContext context, StratumLabels labels) => Text(
    _props.emptyLabel ?? labels.noCommentsLabel,
    style: _ink(
      StratumTextStyle.body.s14,
      context,
      _props.customStyle?.emptyColor,
    ),
  );

  Widget _comment(BuildContext context, _Row row) {
    final comment = row.comment!;
    final level = StratumCommentLevel.forDepth(row.depth);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: Builder(
        builder: (rowContext) => Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) => _press(
            Focus.of(rowContext, createDependency: false),
            event.position,
          ),
          onPointerUp: (_) => _endPress(),
          onPointerCancel: (_) => _endPress(),
          child:
              _props.commentBuilder?.call(
                context,
                comment,
                level,
                row.parentAuthor,
              ) ??
              StratumComment(
                comment: comment,
                level: level,
                replyToAuthor: row.parentAuthor,
                showActions: false,
              ),
        ),
      ),
    );
  }

  Widget _replyForm(BuildContext context, _Row row) {
    return Focus(
      focusNode: _formNode,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: _indented(
        row.depth + 1,
        _props.replyFormBuilder!(context, row.comment!),
      ),
    );
  }

  Widget _showMore(StratumLabels labels, _Row row) {
    final comment = row.comment!;
    return _indented(
      row.depth + 1,
      _startAligned(
        StratumButton(
          label: (_props.showMoreRepliesLabel ?? labels.showMoreRepliesLabel)(
            comment.hiddenReplyCount,
          ),
          style: StratumButtonStyle.ghost,
          size: WidgetSize.small,
          onPressed: () => _props.onLoadMoreReplies!(comment),
        ),
      ),
    );
  }

  Widget _loadMore(StratumLabels labels) => _startAligned(
    StratumButton(
      label: _props.loadMoreLabel ?? labels.loadMoreCommentsLabel,
      style: StratumButtonStyle.outline,
      onPressed: _props.onLoadMore,
    ),
  );

  Widget _startAligned(Widget child) =>
      Align(alignment: AlignmentDirectional.centerStart, child: child);

  /// [child] indented from the start by the step of a reply at [depth].
  Widget _indented(int depth, Widget child) => ContainerLayout(
    style: WidgetStyle(
      padding: SpaceDirectional.insetOnly(
        start: _indentStep * math.min(depth, _deepestLevel),
      ),
    ),
    child: child,
  );

  TextStyle _ink(StratumTextStyle style, BuildContext context, Color? custom) {
    final built = style.colorPrimary.build(context);
    return built.copyWith(
      color: custom ?? built.color?.withValues(alpha: _inkOpacity),
    );
  }
}

class _Row {
  new(
    this.kind, {
    required this.before,
    this.comment,
    this.depth = 0,
    this.parentAuthor,
    this.ids = const [],
    this.total = 0,
  }) : key = ValueKey(CommentRowKey(kind: kind, ids: ids));

  final CommentRowKind kind;

  /// The kind of the row above, or null for the first row.
  final CommentRowKind? before;

  /// The comment a comment, reply form, or Show more replies row belongs to.
  final StratumCommentData? comment;
  final int depth;
  final String? parentAuthor;

  /// The ids from the page down to [comment], which keep rows apart when two
  /// parents hold a child of the same id.
  final List<String> ids;

  /// The count a header reads.
  final int total;

  /// Tells this row from the others, whatever characters an id holds.
  final ValueKey<CommentRowKey> key;
}

/// Fails a debug build, naming the id, when two comments under one parent
/// share an id: their rows would take one key.
void _assertSiblingIdsUnique(List<StratumCommentData> siblings) {
  final seen = <String>{};
  for (final comment in siblings) {
    assert(
      seen.add(comment.id),
      'StratumCommentsBlock: two comments under one parent share the id '
      '"${comment.id}"; each id must be unique among its siblings.',
    );
    _assertSiblingIdsUnique(comment.replies);
  }
}

/// The rows of the thread [props] describes, top to bottom.
List<_Row> _rowsOf(_CommentsProps props) {
  assert(() {
    _assertSiblingIdsUnique(props.comments);
    return true;
  }(), 'comment ids must be unique among siblings');
  final total = props.totalCount ?? _countAll(props.comments);
  final rows = <_Row>[];
  void add(CommentRowKind kind, {int total = 0}) => rows.add(
    _Row(kind, before: rows.isEmpty ? null : rows.last.kind, total: total),
  );
  if (total > 0) add(CommentRowKind.header, total: total);
  if (total == 0 && props.comments.isEmpty) {
    add(CommentRowKind.empty);
  } else {
    for (final comment in props.comments) {
      _addThread(rows, props, comment, depth: 0, parentIds: const []);
    }
    if (props.onLoadMore != null && _holdsUnpassedComments(props)) {
      add(CommentRowKind.loadMore);
    }
  }
  add(CommentRowKind.form);
  return rows;
}

/// Adds [comment], the form open under it, its replies, and the button for
/// its hidden replies to [rows], in the order they read.
void _addThread(
  List<_Row> rows,
  _CommentsProps props,
  StratumCommentData comment, {
  required int depth,
  required List<String> parentIds,
  String? parentAuthor,
}) {
  final ids = [...parentIds, comment.id];
  void add(CommentRowKind kind) => rows.add(
    _Row(
      kind,
      before: rows.isEmpty ? null : rows.last.kind,
      comment: comment,
      depth: depth,
      parentAuthor: parentAuthor,
      ids: ids,
    ),
  );
  add(CommentRowKind.comment);
  if (props.replyFormBuilder != null && listEquals(props.replyingToPath, ids)) {
    add(CommentRowKind.replyForm);
  }
  for (final reply in comment.replies) {
    _addThread(
      rows,
      props,
      reply,
      depth: depth + 1,
      parentIds: ids,
      parentAuthor: comment.author,
    );
  }
  if (comment.hiddenReplyCount > 0 && props.onLoadMoreReplies != null) {
    add(CommentRowKind.showMore);
  }
}

/// The keys of the comment rows in [rows].
Set<ValueKey<CommentRowKey>> _commentKeysOf(List<_Row> rows) => {
  for (final row in rows)
    if (row.kind == CommentRowKind.comment) row.key,
};

/// Keeps a row built while it scrolls off screen in a sliver, so a draft
/// typed in a form is not lost; a box keeps every row anyway.
class _KeepAlive extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// Fades a row in and opens the room for it by the comment-insert motion; a
/// row that was there from the start, or any row under reduced motion, shows
/// at once. A curve that runs outside 0 to 1 draws its overshoot as full
/// opacity and as extra room, never as an invalid value.
class _Entrance extends StatelessWidget {
  const new({super.key, required this.animates, required this.child});

  final bool animates;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = conversationMotion(
      context,
      ConversationMoment.commentInsert,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: animates ? 0 : 1, end: 1),
      duration: motion.duration,
      curve: motion.curve,
      builder: (context, progress, child) => ClipRect(
        clipBehavior: progress < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: math.max(progress, 0),
          child: Opacity(
            opacity: clampDouble(progress, 0, 1),
            alwaysIncludeSemantics: true,
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
      child: child,
    );
  }
}

/// The indent of one reply level, which Figma draws as 44 px.
const double _indentStep = 44;

/// The deepest level that indents: replies below it draw at its indent.
const int _deepestLevel = 2;

/// The opacity of the count header and the empty text over their theme color.
const double _inkOpacity = 0.8;

/// How many comments [comments] holds, replies and the hidden replies the
/// app has not passed yet included.
int _countAll(List<StratumCommentData> comments) => comments.fold(
  0,
  (sum, comment) =>
      sum + 1 + comment.hiddenReplyCount + _countAll(comment.replies),
);

/// Whether the app may hold comments it has not passed: always, until it
/// names a `totalCount` that the passed comments and the hidden replies
/// already reach.
bool _holdsUnpassedComments(_CommentsProps props) {
  final total = props.totalCount;
  return total == null || total > _countAll(props.comments);
}

/// Whether [node] is still on screen and can take focus.
bool _takesFocus(FocusNode node) =>
    (node.context?.mounted ?? false) && node.canRequestFocus;

bool _isInsideField(FocusNode node) =>
    node.context?.findAncestorWidgetOfExactType<EditableText>() != null;
