/// Where a chat's first load of messages stands, as the app reports it.
enum StratumChatFirstLoad {
  /// The first messages are still on their way; the chat shows a skeleton.
  loading,

  /// The first load failed; the chat shows an error text and, when the app
  /// can retry, a Retry button.
  failed,

  /// The first load ended; the chat shows its messages, or its empty text.
  done,
}
