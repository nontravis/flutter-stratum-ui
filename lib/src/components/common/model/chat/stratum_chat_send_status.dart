/// How far a message the user sent has got on its way to the other side.
enum StratumChatSendStatus {
  /// The message is on its way and nothing has confirmed it yet.
  sending,

  /// The server accepted the message.
  sent,

  /// The other side opened the message.
  read,

  /// The message did not go out and waits for a retry or a discard.
  failed,
}
