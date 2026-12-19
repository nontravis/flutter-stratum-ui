import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_reaction.freezed.dart';

/// One emoji that people put on a chat message, with how many did.
@valueModel
abstract class StratumChatReaction with _$StratumChatReaction {
  const factory({
    /// The emoji, such as a thumbs up.
    required String emoji,

    /// How many people reacted with [emoji].
    required int count,

    /// Whether the current user is one of them.
    @Default(false) bool mine,
  }) = _StratumChatReaction;
}
