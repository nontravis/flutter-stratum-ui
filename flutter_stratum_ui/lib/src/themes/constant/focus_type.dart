/// How a focusable node shows its focus ring.
enum FocusType {
  /// A text-entry node: the ring shows whenever it holds focus.
  focused,

  /// Every other focusable node: the ring follows the shared rule: shown
  /// after a key or where a shortcut its keys ran moves the focus, hidden
  /// after a pointer press, the platform default before any input, and an
  /// always-traditional or always-touch strategy wins.
  focusedVisible,

  /// Never focusable.
  none,

  /// Focusable, never ringed.
  invisible;

  bool get isAnyFocused => isFocused || isFocusedVisible;
  bool get isFocused => this == focused;
  bool get isFocusedVisible => this == focusedVisible;
  bool get isNone => this == none;
  bool get isInvisible => this == invisible;

  bool get isNotFocused => !isFocused;
  bool get isNotFocusedVisible => !isFocusedVisible;
  bool get isNotNone => !isNone;
  bool get isNotInvisible => !isInvisible;
}
