/// The side of its trigger an overlay opens on.
///
/// `start` and `end` follow the text direction, so they mirror in a
/// right-to-left app.
enum StratumOverlaySide {
  /// Above the trigger.
  top,

  /// Below the trigger.
  bottom,

  /// Before the trigger, along the text direction.
  start,

  /// After the trigger, along the text direction.
  end,
}
