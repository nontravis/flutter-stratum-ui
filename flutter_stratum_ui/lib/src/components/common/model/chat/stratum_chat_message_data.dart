import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_message_data.freezed.dart';

/// One message of a chat list.
@valueModel
abstract class StratumChatMessageData with _$StratumChatMessageData {
  const factory({
    /// What tells this message from the others of the same chat; it never
    /// changes while the message lives.
    required String id,

    /// Who wrote the message.
    required StratumChatUser author,

    /// When the message was sent.
    required DateTime time,

    /// The words of the message; null for a message of attachments alone.
    String? text,

    /// How far the message the current user sent has got; null for a message
    /// of someone else.
    StratumChatSendStatus? status,

    /// The pictures and files of the message.
    @Default(<StratumChatAttachment>[]) List<StratumChatAttachment> attachments,

    /// The id of the message this one answers; null when it answers none.
    String? replyTo,

    /// The emoji on the message.
    @Default(<StratumChatReaction>[]) List<StratumChatReaction> reactions,

    /// When the author last edited the message; null when never.
    DateTime? editedAt,

    /// Whether the author deleted the message; it then shows the deleted word.
    @Default(false) bool deleted,

    /// Whether the words are still arriving.
    @Default(false) bool streaming,

    /// Whether an AI assistant wrote the message; it shows as markdown with
    /// the copy and regenerate bar.
    @Default(false) bool isAssistant,
  }) = _StratumChatMessageData;
}
