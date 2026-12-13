import 'package:flutter_chat_core/flutter_chat_core.dart' as core;
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';

const _revisionKey = 'revision';

/// Indexes [messages] by id, the lookup the list engine's messages resolve
/// back through.
Map<String, StratumChatMessageData> indexChatMessages(
  Iterable<StratumChatMessageData> messages,
) => {for (final message in messages) message.id: message};

/// Returns the Stratum message that [id] names, or null when none does.
StratumChatMessageData? findChatMessage(
  Map<String, StratumChatMessageData> index,
  String id,
) => index[id];

/// Maps [data] to the chat core message the list engine holds.
///
/// A chat core message holds one body: a streaming message maps to a text
/// stream, the first attachment picks an image or file message, and any other
/// message maps to text. The words of a stream or file, the author, and every
/// attachment stay in [data]; the list resolves them back by id, and the view
/// reads [data] for display, never the core fields.
///
/// `deletedAt` is the message time when [data] is deleted, and an image's
/// width and height are its aspect ratio over 1: both are synthetic marks, not
/// real values. A `revision` in the metadata is the hash of the whole [data],
/// so any change, even one the core fields drop, makes an unequal message and
/// the list engine applies the update.
core.Message toChatCoreMessage(StratumChatMessageData data) {
  final metadata = <String, dynamic>{_revisionKey: data.hashCode};
  final deletedAt = data.deleted ? data.time : null;
  final status = _status(data.status);
  final first = data.attachments.isEmpty ? null : data.attachments.first;

  if (data.streaming) {
    return core.Message.textStream(
      id: data.id,
      authorId: data.author.id,
      replyToMessageId: data.replyTo,
      createdAt: data.time,
      deletedAt: deletedAt,
      updatedAt: data.editedAt,
      metadata: metadata,
      status: status,
      streamId: data.id,
    );
  }
  return switch (first) {
    StratumChatAttachmentMedia() => core.Message.image(
      id: data.id,
      authorId: data.author.id,
      replyToMessageId: data.replyTo,
      createdAt: data.time,
      deletedAt: deletedAt,
      updatedAt: data.editedAt,
      metadata: metadata,
      status: status,
      source: first.id,
      text: data.text,
      width: first.aspectRatio,
      height: 1,
    ),
    StratumChatAttachmentFile() => core.Message.file(
      id: data.id,
      authorId: data.author.id,
      replyToMessageId: data.replyTo,
      createdAt: data.time,
      deletedAt: deletedAt,
      updatedAt: data.editedAt,
      metadata: metadata,
      status: status,
      source: first.id,
      name: first.name,
    ),
    null => core.Message.text(
      id: data.id,
      authorId: data.author.id,
      replyToMessageId: data.replyTo,
      createdAt: data.time,
      deletedAt: deletedAt,
      editedAt: data.editedAt,
      metadata: metadata,
      status: status,
      text: data.text ?? '',
    ),
  };
}

core.MessageStatus? _status(StratumChatSendStatus? status) => switch (status) {
  null => null,
  StratumChatSendStatus.sending => core.MessageStatus.sending,
  StratumChatSendStatus.sent => core.MessageStatus.sent,
  StratumChatSendStatus.read => core.MessageStatus.seen,
  StratumChatSendStatus.failed => core.MessageStatus.error,
};
