import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/button_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/date_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message/stratum_chat_message_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file_attachment/stratum_file_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_bubble_column.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_bubble_pictures.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_fill.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_size_change.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/file_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the avatar in logical px.
const double _avatarSide = 32;

/// The share of the message's width a bubble may take before its text wraps.
const double _bubbleShare = 0.75;

/// The narrowest bubble and picture row when a message has pictures: four
/// square tiles of 48 px, Android's smallest tap target, 8 px apart.
const double _pictureRowLeast = 216;

/// How far toward the start edge a swipe must drag the bubble to start a
/// reply, in logical px.
const double _swipeThreshold = 64;

/// How far toward the start edge the bubble follows the finger, in logical px.
const double _swipeReach = 96;

/// The word that joins the time and the edited word.
const String _timeJoiner = '·';

/// How much of the white on-color text the paperclip of an outgoing file
/// keeps.
const double _outgoingIconOpacity = 0.6;

/// How many actions a bottom actions bar holds, one per role.
const int _barRoles = 4;

/// Shows one sent or received message of a conversation: its text and files in
/// one bubble and its pictures under it, with the time and, for a sent
/// message, how far it has got.
///
/// Also called: Chat bubble, Message bubble.
///
/// An incoming message draws its [avatar] at the start edge, the bubble to
/// the avatar's side with the tail at its bottom start, and the time under the
/// bubble. An outgoing message ([outgoing]) draws no avatar, a blue bubble at
/// the end edge with the tail at its bottom end, white text, and the time with
/// its [status] under it. Tails and sides mirror in right-to-left.
///
/// The bubble holds, from the top, the [cover], the [title] over a divider,
/// the [above] slot, the text, the files, and the [actions]. The bubble hugs
/// its content up to 75% of the message's width, and the text wraps past that.
/// The text shows whole, never cut. The pictures draw in one row 8 px under
/// the bubble, as wide as it, at least 216 px, with no bubble of their own when
/// the message holds nothing else; the [below] slot follows the pictures.
/// [textBuilder] draws the text in place of [text]. The time reads "5 min
/// ago" and "3 hr ago" until a day has passed, then the short date and clock
/// time of the locale; [now] sets the moment it counts from (null reads the
/// clock). [edited] adds the edited word to the time, and [deleted] replaces
/// the text with the deleted word and drops the attachments.
///
/// [onReplyPressed] adds a Reply button first in the action bar, the screen
/// reader's Reply action, and a swipe of the bubble toward the start edge that
/// settles back; a deleted message offers none. [onLongPress] and
/// [onSecondaryTap] report the global position on the bubble and draw no menu.
///
/// A picture is a button only when [onMediaPressed] is set, a file name is a
/// link only when [onFilePressed] is set, and Retry and the discard icon show
/// only for a failed [status] with [onRetryPressed] or [onDiscardPressed] set,
/// so no control is dead. The package never opens a file or resends: the app
/// does.
///
/// ## Use when
///
/// - Each message of a one-to-one or group thread needs its text, files, or
///   images in one bubble
///
/// ## Don't use when
///
/// - A system event such as "User joined" shows; use the inline alert instead
/// - The scrolling conversation container is built; use the chat view instead
///
/// ## Accessibility
///
/// - The message is one node that reads the [sender], the title, and the text
///   as "Anna: Title. Text", or [semanticsLabel] in their place; the files,
///   actions, pictures, time, and status follow as its own nodes in that
///   order, so each control stays reachable
/// - The avatar adds no node of its own; the sender reads once
/// - The Reply action rides on the message's own node, and the swipe and the
///   long press add no node
/// - Tab moves through the file names, the actions, the pictures, and Retry
///   in reading order; Enter or Space presses the focused one
/// - Pictures, file names, and actions keep the platform's smallest tap target
///   (48 px on Android, 44 px on iOS, 24 px on desktop and web)
/// - Under 200% text scale the text, the title, and the time wrap; the avatar
///   and icons keep their size
/// - A failed message shows the Retry text and an icon, never color alone
/// - The outgoing bubble's white text on the brand blue reads 3.76:1 in the
///   light theme and 5.25:1 in the dark theme, as the design draws it; under
///   high contrast a stronger blue lifts the light theme to 5.25:1. A
///   [customStyle] `textColor` or `bubbleColor` replaces the pair for a
///   contrast exception
class StratumChatMessage extends StratumStatelessWidget {
  const new({
    super.key,
    required this.sender,
    this.avatar,
    this.title,
    this.text,
    this.textBuilder,
    this.attachments = const [],
    this.time,
    this.now,
    this.status,
    this.badge,
    this.cover,
    this.actions = const [],
    this.above,
    this.below,
    this.outgoing = false,
    this.edited = false,
    this.deleted = false,
    this.showAvatar = true,
    this.showTime = true,
    this.semanticsLabel,
    this.editedLabel,
    this.deletedLabel,
    this.replyLabel,
    this.messageOptionsLabel,
    this.onMediaPressed,
    this.onFilePressed,
    this.onRetryPressed,
    this.onDiscardPressed,
    this.onReplyPressed,
    this.onLongPress,
    this.onSecondaryTap,
    this.customStyle,
  }) : assert(sender != '', 'StratumChatMessage.sender must not be empty.'),
       assert(title != '', 'StratumChatMessage.title must not be empty.'),
       assert(badge != '', 'StratumChatMessage.badge must not be empty.'),
       assert(
         semanticsLabel != '',
         'StratumChatMessage.semanticsLabel must not be empty.',
       ),
       assert(
         editedLabel != '',
         'StratumChatMessage.editedLabel must not be empty.',
       ),
       assert(
         deletedLabel != '',
         'StratumChatMessage.deletedLabel must not be empty.',
       ),
       assert(
         replyLabel != '',
         'StratumChatMessage.replyLabel must not be empty.',
       ),
       assert(
         messageOptionsLabel != '',
         'StratumChatMessage.messageOptionsLabel must not be empty.',
       );

  /// Who wrote the message. A screen reader reads it first, and the avatar
  /// draws its initials from it when [avatar] is null.
  final String sender;

  /// The sender's picture; null draws the initials of [sender].
  final ImageProvider? avatar;

  /// The heading of the bubble, drawn above a divider.
  final String? title;

  /// The message text, drawn whole.
  final String? text;

  /// Draws the text in place of [text], such as a markdown or a streaming
  /// body; the widget it builds reads as its own node under the message.
  final Widget? textBuilder;

  /// The pictures and files of the message, each in the order given: the
  /// pictures draw under the bubble and the files inside it.
  final List<StratumChatAttachment> attachments;

  /// When the message was sent, read in local time; null shows no time.
  final DateTime? time;

  /// The moment [time] counts from; null reads the clock.
  final DateTime? now;

  /// How far an outgoing message has got, drawn beside the time; null shows
  /// none, and an incoming message never shows one.
  final StratumChatSendStatus? status;

  /// A short word in a badge above the bubble, such as "New".
  final String? badge;

  /// A picture or other widget at the top of the bubble, edge to edge.
  final Widget? cover;

  /// Buttons at the bottom of the bubble, such as `StratumButton`s.
  ///
  /// A button that sets no size draws small. Each action must answer
  /// intrinsic width queries, as a button does; a `LayoutBuilder` cannot, and
  /// a debug build asserts.
  final List<Widget> actions;

  /// A slot above the text inside the bubble, such as a quoted reply.
  final Widget? above;

  /// A slot under the bubble, such as the reactions.
  final Widget? below;

  /// Whether the user sent the message: it sits at the end edge in blue with
  /// no avatar.
  final bool outgoing;

  /// Whether the message was edited: the time ends with the edited word.
  final bool edited;

  /// Whether the message was deleted: the deleted word replaces the text and
  /// the attachments.
  final bool deleted;

  /// Whether the avatar shows; false keeps its room, so grouped messages line
  /// up.
  final bool showAvatar;

  /// Whether the time shows.
  final bool showTime;

  /// What a screen reader reads in place of the sender, the title, and the
  /// text; null reads them as "sender: title. text".
  final String? semanticsLabel;

  /// The edited word in place of the built-in one, in English or Thai.
  final String? editedLabel;

  /// The deleted word in place of the built-in one, in English or Thai.
  final String? deletedLabel;

  /// The name of the Reply button and of the screen reader's Reply action in
  /// place of the built-in one, in English or Thai.
  final String? replyLabel;

  /// The name of the screen reader's menu action in place of the built-in
  /// "Message options", in English or Thai.
  final String? messageOptionsLabel;

  /// Called with the picture when it is tapped or Enter or Space presses it;
  /// null leaves each picture as a plain image.
  final ValueChanged<StratumChatAttachmentMedia>? onMediaPressed;

  /// Called with the file when its name is tapped or Enter presses it; null
  /// leaves each name as plain text.
  final ValueChanged<StratumChatAttachmentFile>? onFilePressed;

  /// Called when Retry of a failed [status] is pressed; null shows no Retry.
  final VoidCallback? onRetryPressed;

  /// Called when the discard icon of a failed [status] is pressed; null shows
  /// none.
  final VoidCallback? onDiscardPressed;

  /// Called when the reader starts a reply: by the Reply button, by the screen
  /// reader's Reply action, or by a swipe of the bubble toward the start edge.
  /// Null draws none of the three, and a deleted message offers none.
  final VoidCallback? onReplyPressed;

  /// Called with the global position of a long press on the bubble, or with
  /// the centre of the bubble when the screen reader's Message options action,
  /// Shift+F10, or the context-menu key asks; the app draws its own menu
  /// there. The message draws none, and a set callback makes the message a
  /// tab stop.
  final ValueChanged<Offset>? onLongPress;

  /// Called with the global position of a click with the secondary button on
  /// the bubble; the app draws its own menu there. The message draws none.
  final ValueChanged<Offset>? onSecondaryTap;

  /// The message's own colors over the theme's, field by field.
  final StratumChatMessageCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => _message(
        context,
        theme,
        constraints.hasBoundedWidth
            ? constraints.maxWidth * _bubbleShare
            : null,
      ),
    );
  }

  Widget _message(
    BuildContext context,
    StratumTheme theme,
    double? bubbleReach,
  ) {
    final slots = _bubbleWithSlots(context, theme);
    final reached = bubbleReach == null
        ? slots
        : ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bubbleReach),
            child: slots,
          );
    BuildContext? anchor;
    final content = Builder(
      builder: (context) {
        anchor = context;
        return reached;
      },
    );
    final body = outgoing
        ? Align(alignment: AlignmentDirectional.centerEnd, child: content)
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: _withAvatar(theme, content),
          );
    final line = _timeLine(context, theme);
    final reply = _replyAction;
    final press = onLongPress;
    final menu = press == null
        ? null
        : () {
            final at = _centreOf(anchor);
            if (at != null) press(at);
          };
    final gestures = _withGestures(body, reply);
    final actions = <CustomSemanticsAction, VoidCallback>{};
    if (reply != null) {
      actions[CustomSemanticsAction(label: _replyWord(context))] = reply;
    }
    if (menu != null) {
      actions[CustomSemanticsAction(
            label:
                messageOptionsLabel ??
                builtInLabelsOf(context).messageOptionsLabel,
          )] =
          menu;
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticsLabel ?? _readLabel(context),
      customSemanticsActions: actions,
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: outgoing ? theme.space.xs5 : theme.space.xs3,
        children: [
          if (menu == null)
            gestures
          else
            _MessageMenuKeys(onMenu: menu, child: gestures),
          ?line,
        ],
      ),
    );
  }

  /// What a screen reader reads for the message: the sender, then the title
  /// and the text. The pictures, files, actions, time, and status follow as
  /// their own nodes under it, so each control stays reachable.
  String _readLabel(BuildContext context) {
    final body = deleted
        ? _deletedWord(context)
        : (textBuilder == null ? text : null);
    final parts = [?title, ?body];
    return parts.isEmpty ? sender : '$sender: ${parts.join('. ')}';
  }

  /// The reply to start, or null while none can start: no callback, or a
  /// deleted message.
  VoidCallback? get _replyAction => deleted ? null : onReplyPressed;

  String _replyWord(BuildContext context) =>
      replyLabel ?? builtInLabelsOf(context).replyLabel;

  Offset? _centreOf(BuildContext? anchor) {
    final box = anchor?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  Widget _withGestures(Widget body, VoidCallback? reply) {
    final press = onLongPress;
    final secondary = onSecondaryTap;
    var wrapped = body;
    if (reply != null) wrapped = _SwipeToReply(onReply: reply, child: wrapped);
    if (press == null && secondary == null) return wrapped;
    return GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: press == null
          ? null
          : (details) => press(details.globalPosition),
      onSecondaryTapUp: secondary == null
          ? null
          : (details) => secondary(details.globalPosition),
      child: PressSurface(child: wrapped),
    );
  }

  String _deletedWord(BuildContext context) =>
      deletedLabel ?? builtInLabelsOf(context).messageDeletedLabel;

  Widget _withAvatar(StratumTheme theme, Widget content) => RowLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    gap: theme.space.xs2,
    children: [
      if (showAvatar)
        StratumCircleAvatar.decorative(
          name: sender,
          image: avatar,
          style: avatar == null
              ? StratumAvatarStyle.subtle
              : StratumAvatarStyle.image,
          customSize: _avatarSide,
        )
      else
        const SizedBox(width: _avatarSide),
      Flexible(child: content),
    ],
  );

  Widget _bubbleWithSlots(BuildContext context, StratumTheme theme) {
    final badgeText = badge;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: outgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      gap: theme.space.xs2,
      children: [
        if (badgeText != null && !outgoing)
          StratumBadge(
            label: badgeText,
            variant: StratumBadgeVariant.subtle,
            color: StratumBadgeColor.black,
          ),
        _bubbleWithPictures(context, theme),
        if (!deleted) ?below,
      ],
    );
  }

  List<StratumChatAttachmentMedia> get _media => deleted
      ? const []
      : attachments.whereType<StratumChatAttachmentMedia>().toList();

  List<StratumChatAttachmentFile> get _files => deleted
      ? const []
      : attachments.whereType<StratumChatAttachmentFile>().toList();

  bool get _hasBubbleContent =>
      deleted ||
      title != null ||
      cover != null ||
      above != null ||
      text != null ||
      textBuilder != null ||
      _files.isNotEmpty ||
      actions.isNotEmpty ||
      _replyAction != null;

  /// The bubble with its pictures under it; the pictures alone when the bubble
  /// would be empty.
  ///
  /// A message that carries pictures keeps one tree shape while it is deleted,
  /// with an empty picture row, so its bubble keeps its state and its size
  /// change moves.
  Widget _bubbleWithPictures(BuildContext context, StratumTheme theme) {
    if (!attachments.any((item) => item is StratumChatAttachmentMedia)) {
      return _bubble(context, theme);
    }
    final pictures = _media;
    final row = pictures.isEmpty
        ? const SizedBox.shrink()
        : StratumMediaAttachment(
            media: pictures,
            onMediaPressed: onMediaPressed,
          );
    if (!_hasBubbleContent) return row;
    return ChatBubblePictures(
      gap: pictures.isEmpty ? 0 : theme.space.xs2,
      leastWidth: pictures.isEmpty ? 0 : _pictureRowLeast,
      bubble: _bubble(context, theme),
      pictures: row,
    );
  }

  Widget _bubble(BuildContext context, StratumTheme theme) {
    final colors = theme.color;
    final radius = Radius.circular(theme.radius.md);
    final fill =
        customStyle?.bubbleColor ??
        (outgoing
            ? outgoingChatFill(context, theme)
            : colors.background.defaults.surface);
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: fill,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadiusDirectional.only(
          topStart: radius,
          topEnd: radius,
          bottomStart: outgoing ? radius : Radius.zero,
          bottomEnd: outgoing ? Radius.zero : radius,
        ),
      ),
      child: _grows(
        context,
        ChatBubbleColumn(
          // A title's divider spans the bubble, so the other parts grow to
          // the widest.
          stretch: title != null,
          fillsLast: _hasActions && _actionsFitBar,
          children: [
            if (!deleted) ?cover,
            if (title != null) _titleBlock(context, theme),
            if (!deleted) ?above,
            _textBlock(context, theme),
            if (_files.isNotEmpty) _filesBlock(theme),
            if (_hasActions) _actionsBlock(context, theme),
          ],
        ),
      ),
    );
  }

  /// Moves a change of the bubble's size on the theme's bubble motion. A
  /// bubble that draws its text through [textBuilder] is left alone: its text
  /// grows at the pace of the streaming reveal, which sets its own pace.
  Widget _grows(BuildContext context, Widget content) {
    final motion = conversationMotion(context, ConversationMoment.bubbleChange);
    if (textBuilder != null) return content;
    return ChatSizeChange(motion: motion, child: content);
  }

  Color _textColor(StratumTheme theme) =>
      customStyle?.textColor ??
      (outgoing
          ? theme.color.text.defaults.primaryOnColor
          : theme.color.text.defaults.primary);

  TextStyle _inkStyle(BuildContext context, StratumTextStyle style) => style
      .colorPrimary
      .build(context)
      .copyWith(color: _textColor(StratumTheme.of(context)));

  Widget _titleBlock(BuildContext context, StratumTheme theme) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: theme.space.xs3,
    style: WidgetStyle(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: theme.space.sm,
        vertical: theme.space.xs2,
      ),
    ),
    children: [
      ExcludeSemantics(
        child: Text(
          title!,
          style: _inkStyle(context, StratumTextStyle.paragraph.s16.semiBold),
        ),
      ),
      const StratumDivider(),
    ],
  );

  Widget _textBlock(BuildContext context, StratumTheme theme) {
    final padding = EdgeInsetsDirectional.fromSTEB(
      theme.space.sm,
      theme.space.xs2,
      theme.space.sm,
      theme.space.xs2,
    );
    final Widget? body;
    if (deleted) {
      body = ExcludeSemantics(
        child: Text(
          _deletedWord(context),
          style: _inkStyle(context, StratumTextStyle.paragraph.s14.regular),
        ),
      );
    } else if (textBuilder != null) {
      body = textBuilder;
    } else if (text != null) {
      body = ExcludeSemantics(
        child: Text(
          text!,
          style: _inkStyle(context, StratumTextStyle.paragraph.s14.regular),
        ),
      );
    } else {
      body = null;
    }
    if (body == null) return const SizedBox.shrink();
    return ContainerLayout(
      style: WidgetStyle(padding: padding),
      child: body,
    );
  }

  Widget _filesBlock(StratumTheme theme) => StratumFileAttachment(
    files: _files,
    onFilePressed: onFilePressed,
    customStyle: outgoing ? _outgoingFileStyle(theme) : null,
  );

  StratumFileAttachmentCustomStyle _outgoingFileStyle(StratumTheme theme) {
    final onColor = theme.color.text.defaults.primaryOnColor;
    return StratumFileAttachmentCustomStyle(
      linkColor: customStyle?.textColor ?? onColor,
      iconColor: onColor.withValues(alpha: _outgoingIconOpacity),
    );
  }

  /// The Reply button, when [onReplyPressed] is set, then [actions].
  List<Widget> _actionButtons(BuildContext context) {
    final reply = _replyAction;
    return [
      if (reply != null)
        StratumButton(
          label: _replyWord(context),
          style: StratumButtonStyle.outline,
          size: WidgetSize.small,
          onPressed: reply,
        ),
      ...actions,
    ];
  }

  /// Whether the bubble shows an actions block.
  bool get _hasActions =>
      !deleted && (actions.isNotEmpty || _replyAction != null);

  /// Whether the actions fit the four roles of a bottom actions bar; more
  /// take a wrapping row of their own.
  bool get _actionsFitBar =>
      actions.length + (_replyAction == null ? 0 : 1) <= _barRoles;

  /// The actions in a small bottom actions bar, as Figma draws them, padded
  /// by the small space on every side. The last action takes the primary role
  /// and the ones before it the secondary, tertiary, and negative roles, so
  /// the two last share the width and the others hug.
  Widget _actionsBlock(BuildContext context, StratumTheme theme) {
    final buttons = _actionButtons(context);
    final padding = EdgeInsets.all(theme.space.sm);
    if (!_actionsFitBar) {
      return ContainerLayout(
        style: WidgetStyle(padding: padding),
        child: ButtonSizeScope(
          size: WidgetSize.small,
          child: WrapLayout(
            gap: theme.space.xs2,
            runGap: theme.space.xs2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: buttons,
          ),
        ),
      );
    }
    final roles = [
      for (var i = buttons.length; i < _barRoles; i++) null,
      ...buttons,
    ];
    return StratumBottomActions(
      negativeButton: roles[0],
      tertiaryButton: roles[1],
      secondaryButton: roles[2],
      primaryButton: roles[3],
      size: WidgetSize.small,
      customStyle: StratumBottomActionsStyle(padding: padding),
    );
  }

  Widget? _timeLine(BuildContext context, StratumTheme theme) {
    final moment = time;
    final timeText = _timeText(context, theme, showTime ? moment : null);
    final statusWidget = _statusWidget();
    if (timeText == null && statusWidget == null) return null;
    final row = WrapLayout(
      alignment: outgoing ? WrapAlignment.end : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      gap: theme.space.xs5,
      runGap: theme.space.xs5,
      children: [?timeText, ?statusWidget],
    );
    if (outgoing) return row;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: _avatarSide + theme.space.xs2),
      child: row,
    );
  }

  Widget? _statusWidget() {
    final current = status;
    if (!outgoing || current == null) return null;
    return StratumChatStatus(
      status: current,
      onRetryPressed: onRetryPressed,
      onDiscardPressed: onDiscardPressed,
    );
  }

  /// The time and the edited word as one line; the edited word stands alone
  /// when no time shows, and a message with neither draws none.
  Widget? _timeText(
    BuildContext context,
    StratumTheme theme,
    DateTime? moment,
  ) {
    final words = [
      if (moment != null) messageTimeLabel(context, moment, now: now),
      if (edited) editedLabel ?? builtInLabelsOf(context).editedLabel,
    ];
    if (words.isEmpty) return null;
    return Semantics(
      container: true,
      child: Text(
        words.join(' $_timeJoiner '),
        style: StratumTextStyle.body.s12.regular.colorPrimary
            .build(context)
            .copyWith(color: _timeColor(theme)),
      ),
    );
  }

  /// The time color: the custom one, else the secondary text color.
  Color _timeColor(StratumTheme theme) =>
      customStyle?.timeColor ?? theme.color.text.defaults.secondary;
}

/// Moves its child toward the start edge with the finger and calls [onReply]
/// when it is let go past [_swipeThreshold]; the child then settles back.
///
/// The settle runs on the theme's motion and is instant while motion is
/// reduced. The gesture has no semantics of its own: the Reply button and the
/// screen reader's Reply action are the alternatives.
class _SwipeToReply extends StatefulWidget {
  const new({required this.onReply, required this.child});

  final VoidCallback onReply;
  final Widget child;

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply>
    with SingleTickerProviderStateMixin {
  // The lower bound lets a springy settle swing past rest before it returns.
  late final AnimationController _drag = AnimationController(
    vsync: this,
    value: 0,
    lowerBound: -_swipeReach,
    upperBound: _swipeReach,
  );

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  /// +1 when the start edge is on the right, -1 when it is on the left.
  double get _startSign =>
      Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  void _onUpdate(DragUpdateDetails details) {
    _drag.value = (_drag.value + details.delta.dx * _startSign).clamp(
      0,
      _swipeReach,
    );
  }

  /// Settles the bubble on the theme's spring from the release velocity: the
  /// fill spring once the swipe reached the threshold, the snap spring when it
  /// did not. Under reduced motion the bubble jumps to rest.
  void _onEnd(DragEndDetails details) {
    final reached = _drag.value >= _swipeThreshold;
    _settle(
      reached ? ConversationSpring.swipeFill : ConversationSpring.swipeSnap,
      details.velocity.pixelsPerSecond.dx * _startSign,
    );
    if (reached) widget.onReply();
  }

  /// Settles the bubble back on the snap spring without a reply: the system
  /// took the gesture, as a tap or a vertical scroll does, so the reader let
  /// nothing go.
  void _onCancel() => _settle(ConversationSpring.swipeSnap, 0);

  void _settle(ConversationSpring kind, double velocity) {
    if (_drag.value == 0) return;
    final spring = conversationSpring(context, kind);
    if (spring == null) {
      _drag.value = 0;
    } else {
      _drag.animateWith(SpringSimulation(spring, _drag.value, 0, velocity));
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onHorizontalDragUpdate: _onUpdate,
    onHorizontalDragEnd: _onEnd,
    onHorizontalDragCancel: _onCancel,
    child: AnimatedBuilder(
      animation: _drag,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(_drag.value * _startSign, 0),
        child: child,
      ),
    ),
  );
}

/// Opens the app's menu from the keyboard: Shift+F10 or the context-menu key
/// while the message or one of its controls has focus. The message is a tab
/// stop and draws the theme's focus ring around itself while it is the
/// focused one, so a keyboard reader sees where the menu opens.
class _MessageMenuKeys extends StatefulWidget {
  const new({required this.onMenu, required this.child});

  final VoidCallback onMenu;
  final Widget child;

  @override
  State<_MessageMenuKeys> createState() => _MessageMenuKeysState();
}

class _MessageMenuKeysState extends State<_MessageMenuKeys> {
  final FocusNode _node = FocusNode();
  bool _ringed = false;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  void _onHighlight(bool shown) {
    if (shown == _ringed) return;
    setState(() => _ringed = shown);
  }

  @override
  Widget build(BuildContext context) {
    final focus = StratumTheme.of(context).focus;
    return FocusableActionDetector(
      focusNode: _node,
      onShowFocusHighlight: _onHighlight,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.f10, shift: true): _OpenMenuIntent(),
        SingleActivator(LogicalKeyboardKey.contextMenu): _OpenMenuIntent(),
      },
      actions: {
        _OpenMenuIntent: CallbackAction<_OpenMenuIntent>(
          onInvoke: (_) {
            widget.onMenu();
            return null;
          },
        ),
      },
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: _ringed
              ? Border.all(color: focus.outsideColor, width: focus.outsideWidth)
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

class _OpenMenuIntent extends Intent {
  const new();
}
