import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';

/// Whether a focus ring shows now, one rule every focusable component reads.
///
/// Under [FocusHighlightStrategy.automatic] the last input decides: a key
/// shows the ring, a pointer press hides it; before any input Flutter's
/// platform default decides.
final class FocusVisibility extends ChangeNotifier
    implements ValueListenable<bool> {
  new _();

  static FocusVisibility? _instance;

  /// The rule shared by the whole app.
  ///
  /// Rebinds when the binding's focus manager is not the one it hooked, as
  /// a test binding swaps it between tests.
  static FocusVisibility get instance {
    final shared = _instance ??= FocusVisibility._();
    if (shared._focusManager != FocusManager.instance) shared._bind();
    return shared;
  }

  static final Set<LogicalKeyboardKey> _modifierKeys = {
    LogicalKeyboardKey.shift,
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.alt,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.meta,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  };

  /// The input that last decided the ring; null before any.
  bool? _lastInputWasKey;

  late bool _shown;

  FocusManager? _focusManager;
  PointerRouter? _router;
  HardwareKeyboard? _keyboard;

  /// Whether a focused-visible ring shows now.
  @override
  bool get value {
    final manager = FocusManager.instance;
    return switch (manager.highlightStrategy) {
      FocusHighlightStrategy.alwaysTraditional => true,
      FocusHighlightStrategy.alwaysTouch => false,
      FocusHighlightStrategy.automatic =>
        _lastInputWasKey ??
            manager.highlightMode == FocusHighlightMode.traditional,
    };
  }

  /// Whether a node of [type] shows its ring now.
  bool showsRing(FocusType type) => switch (type) {
    FocusType.focused => true,
    FocusType.focusedVisible => value,
    FocusType.none || FocusType.invisible => false,
  };

  /// Drops the hooks the shared instance registered, each from the object it
  /// registered on, and starts a new instance with no input seen, also where
  /// the focus manager stays the same.
  @visibleForTesting
  static void resetForTesting() {
    _instance
      ?.._unregister()
      ..dispose();
    _instance = null;
  }

  // The hooks stay for the app's life, so a ring read after focus moves by
  // code still knows the last input. A replaced focus manager comes with a
  // cleared keyboard, so the old hooks and the input they saw both go.
  void _bind() {
    _unregister();
    _lastInputWasKey = null;
    final manager = FocusManager.instance;
    final router = GestureBinding.instance.pointerRouter;
    final keyboard = HardwareKeyboard.instance;
    _focusManager = manager..addHighlightModeListener(_onHighlightMode);
    _router = router..addGlobalRoute(_onPointer);
    _keyboard = keyboard..addHandler(_onKey);
    _shown = value;
  }

  void _unregister() {
    _focusManager?.removeHighlightModeListener(_onHighlightMode);
    _router?.removeGlobalRoute(_onPointer);
    _keyboard?.removeHandler(_onKey);
    _focusManager = null;
    _router = null;
    _keyboard = null;
  }

  void _onHighlightMode(FocusHighlightMode mode) => _refresh();

  /// A press hides the ring; any other event only re-reads, since Flutter's
  /// platform default changes with no highlight-mode event when a mouse
  /// first appears on a touch platform.
  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) _lastInputWasKey = false;
    _refresh();
  }

  /// Counts a down or a repeat, as a browser keydown does; returns false, so
  /// the event goes on as if nothing listened.
  bool _onKey(KeyEvent event) {
    if (countsAsKeyInput(event)) {
      _lastInputWasKey = true;
      _refresh();
    }
    return false;
  }

  /// Whether [event] is a key press the rule counts as keyboard input.
  @internal
  bool countsAsKeyInput(KeyEvent event) {
    final isPress = event is KeyDownEvent || event is KeyRepeatEvent;
    return isPress && !event.synthesized && _isTyping(event);
  }

  /// Re-reads the ring state and notifies a change, for a caller that changed
  /// what [value] reads where the framework sends no event, such as a key it
  /// skips or a strategy change that keeps the highlight mode.
  @internal
  void refresh() => _refresh();

  /// Whether the key is neither a modifier nor part of a Control or Meta chord.
  bool _isTyping(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    return !_modifierKeys.contains(event.logicalKey) &&
        !keyboard.isControlPressed &&
        !keyboard.isMetaPressed;
  }

  void _refresh() {
    final now = value;
    if (now == _shown) return;
    _shown = now;
    notifyListeners();
  }
}
