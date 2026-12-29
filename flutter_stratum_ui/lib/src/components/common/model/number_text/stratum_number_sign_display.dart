/// When a number given as a value shows its sign.
///
/// A number that rounds to zero as shown has no sign in any of these.
enum StratumNumberSignDisplay {
  /// A minus below zero, and nothing above it.
  negativeOnly,

  /// A minus below zero and a plus above it.
  always,

  /// No sign, whatever the value.
  never,
}
