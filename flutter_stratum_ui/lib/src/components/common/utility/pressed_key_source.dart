import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/text_entry_guard.dart';

/// The hardware keys held down now, one source every listening shortcut cap
/// reads.
///
/// It watches the keyboard only while it has a listener, never handles a key
/// event, so the app's shortcuts and fields get every key, and forgets every
/// key when the app leaves the resumed state, since a release sent to another
/// app never arrives, until that key is pressed again. It also settles whether
/// a focused text field keeps the held keys, outside any build, so a listener
/// reads a stored answer and never walks the focused element's ancestors. It
/// notifies on every change to any key or to that answer, so a listener
/// filters by its own key and rebuilds only when that key flips.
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

  /// The held keys that type text: by the character of their press or repeat,
  /// or, held before the first listener, by what they are.
  final Set<LogicalKeyboardKey> _textKeys = {};

  /// Whether primary focus was in a text field when last settled; true until
  /// the first settling, so no cap moves on an unknown answer.
  bool _isInField = true;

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

  /// Whether a focused text field keeps the held keys as text: no control,
  /// option, or command is down, and either a held key types text or only
  /// Shift is down, which leads a capital letter.
  bool get fieldKeepsHeldKeys {
    if (!_isInField) return false;
    final down = value;
    if (down.any(_commandingKeys.contains)) return false;
    return down.any(_textKeys.contains) ||
        (down.isNotEmpty && down.every(_shiftKeys.contains));
  }

  static final Set<LogicalKeyboardKey> _commandingKeys = {
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  };

  static final Set<LogicalKeyboardKey> _shiftKeys = {
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
  };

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
  /// shows at once, then starts watching. The first listener arrives during a
  /// build, so the field answer settles after that frame.
  void _start() {
    _down = _keyboardRecord();
    _textKeys.addAll(_down.where(_typesTextByItself));
    _isInField = true;
    HardwareKeyboard.instance.addHandler(_onKey);
    FocusManager.instance.addListener(_onFocusChange);
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onFocusChange());
  }

  /// Whether [key], with no event to read a character from, types text: its
  /// label is one printed character, or it is Space, Enter, or Tab.
  static bool _typesTextByItself(LogicalKeyboardKey key) =>
      keyTypesText(key, key.keyLabel.length == 1 ? key.keyLabel : null);

  /// Settles the field answer, and answers whether it changed.
  bool _settleField() {
    final isInField = primaryFocusInEditableText();
    if (isInField == _isInField) return false;
    _isInField = isInField;
    return true;
  }

  void _onFocusChange() {
    if (_isWatching && _settleField() && _down.isNotEmpty) _notify();
  }

  /// The keyboard's own record of held keys, less the cleared keys.
  Set<LogicalKeyboardKey> _keyboardRecord() => Set.unmodifiable(
    HardwareKeyboard.instance.logicalKeysPressed.difference(_clearedKeys),
  );

  void _stop() {
    final lifecycle = _lifecycle;
    if (lifecycle == null) return;
    HardwareKeyboard.instance.removeHandler(_onKey);
    FocusManager.instance.removeListener(_onFocusChange);
    lifecycle.dispose();
    _lifecycle = null;
    _down = const {};
    _textKeys.clear();
  }

  void _stopWhenUnheard() {
    if (!hasListeners) _stop();
  }

  /// Adds a key on its press and drops it on its release; a repeat adds no
  /// key, yet may show that a key held since before types text. Returns false,
  /// so the event goes on as if nothing listened.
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
    var changed = _settleField();
    if (event is KeyUpEvent) {
      _textKeys.remove(key);
    } else if (keyTypesText(key, event.character)) {
      changed = _textKeys.add(key) || changed;
    }
    if (event is KeyDownEvent && !_down.contains(key)) {
      _set({..._down, key});
    } else if (event is KeyUpEvent && _down.contains(key)) {
      _set(_down.difference({key}));
    } else if (changed) {
      _notify();
    }
    return false;
  }

  void _onLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || _down.isEmpty) return;
    _clearedKeys = {..._clearedKeys, ..._down};
    _textKeys.clear();
    _set(const {});
  }

  void _set(Set<LogicalKeyboardKey> down) {
    _down = Set.unmodifiable(down);
    _notify();
  }

  /// A listener removed while being notified still counts until the
  /// notification ends, so the last one leaving is caught only afterwards.
  void _notify() {
    notifyListeners();
    _stopWhenUnheard();
  }
}
