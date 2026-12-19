/// Where the key caps of keyboard shortcuts show; a shortcut's keys run it
/// either way.
enum StratumShortcutHintVisibility {
  /// Only where a hardware keyboard is in use: always on a desktop, while
  /// the OS reports one on iOS and Android, and on the web unless the last
  /// input was a touch.
  auto,

  /// On every platform.
  always,

  /// Nowhere.
  never,
}
