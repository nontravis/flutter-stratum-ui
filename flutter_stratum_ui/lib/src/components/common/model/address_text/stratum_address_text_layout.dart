/// How much of a code a `StratumAddressText` shows.
enum StratumAddressTextLayout {
  /// The prefix, the start, "…", and the end, such as "0x6885…4123".
  short,

  /// The whole code on one line; with too little room "…" stands just before
  /// the end.
  full,
}
