import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The hardware keys held down now, one source every listening shortcut cap
/// reads.
///
/// It watches the keyboard only while it has a listener, never handles a key
/// event, so the app's shortcuts and fields get every key, and forgets every
/// key when the app leaves the resumed state, since a release sent to another
/// app never arrives, until that key is pressed again. It notifies on every
/// change to any key, so a listener filters by its own key and rebuilds only
/// when that key flips.
final class PressedKeySource extends ChangeNotifier
    implements ValueListenable<Set<LogicalKeyboardKey>> {
  new _();

  static PressedKeySource _instance = PressedKeySource._();

  /// The source shared by the whole app.
  static PressedKeySource get instance => _instance;

  Set<LogicalKeyboardKey> _down = const {};

  /// The keys held at a lifecycle clear and not pressed again since: the
  /// keyboard's own record may still hold them, as their release went to
  /// another app, so a seed from that record leaves them out.
  Set<LogicalKeyboardKey> _clearedKeys = const {};

  /// Clears the held keys on a lifecycle change; non-null exactly while the
  /// keyboard handler is registered.
  AppLifecycleListener? _lifecycle;

  /// The keys held down now.
  ///
  /// Read before the first listener, as a builder does, it is the keyboard's
  /// own record, so a key already held shows at once; a key cleared on a
  /// lifecycle change stays out of it until its next press.
  @override
  Set<LogicalKeyboardKey> get value => _isWatching ? _down : _keyboardRecord();

  /// Whether the keyboard handler is registered.
  @visibleForTesting
  bool get hasHandler => _isWatching;

  bool get _isWatching => _lifecycle != null;

  int _keyEventCount = 0;

  /// How many key events the keyboard handler has been called with.
  @visibleForTesting
  int get keyEventCount => _keyEventCount;

  /// Drops the shared source's handler and listeners and starts a new one.
  ///
  /// The test binding clears every keyboard handler between tests, so a
  /// listener a failed test leaves behind would otherwise keep this source
  /// believing its handler is still registered.
  @visibleForTesting
  static void resetForTesting() {
    _instance
      .._stop()
      ..dispose();
    _instance = PressedKeySource._();
  }

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) _start();
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    _stopWhenUnheard();
  }

  /// Seeds the keys already held, so a key pressed before the first listener
  /// shows at once, then starts watching.
  void _start() {
    _down = _keyboardRecord();
    HardwareKeyboard.instance.addHandler(_onKey);
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
  }

  /// The keyboard's own record of held keys, less the cleared keys.
  Set<LogicalKeyboardKey> _keyboardRecord() => Set.unmodifiable(
    HardwareKeyboard.instance.logicalKeysPressed.difference(_clearedKeys),
  );

  void _stop() {
    final lifecycle = _lifecycle;
    if (lifecycle == null) return;
    HardwareKeyboard.instance.removeHandler(_onKey);
    lifecycle.dispose();
    _lifecycle = null;
    _down = const {};
  }

  void _stopWhenUnheard() {
    if (!hasListeners) _stop();
  }

  /// Adds a key on its press and drops it on its release; a repeat changes
  /// nothing. Returns false, so the event goes on as if nothing listened.
  ///
  /// The keyboard still calls a handler removed while it dispatches an event,
  /// for that event only, so a call after the drop is ignored.
  bool _onKey(KeyEvent event) {
    _keyEventCount++;
    if (!_isWatching) return false;
    final key = event.logicalKey;
    if (event is! KeyRepeatEvent) {
      _clearedKeys = _clearedKeys.difference({key});
    }
    if (event is KeyDownEvent && !_down.contains(key)) {
      _set({..._down, key});
    } else if (event is KeyUpEvent && _down.contains(key)) {
      _set(_down.difference({key}));
    }
    return false;
  }

  void _onLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || _down.isEmpty) return;
    _clearedKeys = {..._clearedKeys, ..._down};
    _set(const {});
  }

  /// A listener removed while being notified still counts until the
  /// notification ends, so the last one leaving is caught only afterwards.
  void _set(Set<LogicalKeyboardKey> down) {
    _down = Set.unmodifiable(down);
    notifyListeners();
    _stopWhenUnheard();
  }
}
