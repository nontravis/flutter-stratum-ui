/// A move a key asks of a tab bar.
///
/// Library-internal: the barrel never exports it; tests read it.
enum TabKey { previous, next, first, last }

/// The index [key] moves the selection to from [current], or null when
/// nothing moves.
///
/// [enabled] holds one flag per tab, in order. A disabled tab is never a
/// target: [TabKey.previous] and [TabKey.next] skip it, and [TabKey.first]
/// and [TabKey.last] take the nearest enabled tab to that end. A move that
/// would land on [current], or past either end, returns null.
///
/// Library-internal: the barrel never exports it; tests read it.
int? nextTabIndex(List<bool> enabled, int current, TabKey key) {
  final target = switch (key) {
    TabKey.previous => enabled.lastIndexWhere((on) => on, current - 1),
    TabKey.next => enabled.indexWhere((on) => on, current + 1),
    TabKey.first => enabled.indexWhere((on) => on),
    TabKey.last => enabled.lastIndexWhere((on) => on),
  };
  return target < 0 || target == current ? null : target;
}
