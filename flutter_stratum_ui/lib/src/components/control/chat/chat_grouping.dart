import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';

/// The longest gap between two messages of one sender that still reads as one
/// group.
const Duration _groupWindow = Duration(minutes: 5);

/// One message of a chat list and how the list draws it: its place in a
/// group, and the day break that opens it.
///
/// Internal: no barrel exports this file.
@immutable
class ChatRow {
  const new({
    required this.message,
    required this.showAvatar,
    required this.showTime,
    this.dayBreak,
  });

  /// The message the row draws.
  final StratumChatMessageData message;

  /// Whether the avatar shows: true on the last message of a group.
  final bool showAvatar;

  /// Whether the time shows: true on the last message of a group.
  final bool showTime;

  /// The moment of this message when it is the first of a new day, so a day
  /// divider opens the row; null otherwise.
  final DateTime? dayBreak;
}

/// Returns a row for each of [messages], oldest first, that groups consecutive
/// messages of one sender within 5 minutes of each other and marks the first
/// message of each new local day.
///
/// A group puts its avatar and time on its last message. A gap of more than 5
/// minutes counts from the message before, never from the first of the group,
/// and a new day always starts a new group.
///
/// Internal: no barrel exports this file.
List<ChatRow> groupMessages(List<StratumChatMessageData> messages) {
  return [
    for (var i = 0; i < messages.length; i++)
      ChatRow(
        message: messages[i],
        showAvatar: _endsGroup(messages, i),
        showTime: _endsGroup(messages, i),
        dayBreak: i > 0 && !_sameDay(messages[i - 1], messages[i])
            ? messages[i].time
            : null,
      ),
  ];
}

bool _endsGroup(List<StratumChatMessageData> messages, int index) {
  if (index == messages.length - 1) return true;
  final current = messages[index];
  final next = messages[index + 1];
  return current.author.id != next.author.id ||
      next.time.difference(current.time) > _groupWindow ||
      !_sameDay(current, next);
}

bool _sameDay(StratumChatMessageData a, StratumChatMessageData b) {
  final first = a.time.toLocal();
  final second = b.time.toLocal();
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
