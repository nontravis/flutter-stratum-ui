import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_user.freezed.dart';

/// A person or an assistant who writes messages in a chat.
///
/// A debug build asserts that [name] is not empty.
@valueModel
abstract class StratumChatUser with _$StratumChatUser {
  @Assert("name != ''", 'StratumChatUser.name must not be empty.')
  const factory({
    /// What tells this user from the others of the same chat.
    required String id,

    /// The name the message shows and a screen reader reads; not empty. Give a
    /// user with no display name a placeholder such as "Guest".
    required String name,

    /// The picture of the user; null shows the initials of [name]. Build the
    /// provider once and keep it: one without value equality, such as a fresh
    /// `MemoryImage` on each build, makes the list update every message on
    /// each rebuild.
    ImageProvider? avatar,
  }) = _StratumChatUser;
}
