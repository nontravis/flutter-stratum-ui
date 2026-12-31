import 'dart:async';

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
/// app never arrives, until that key is pressed again. It also decides once
/// per key, outside any build, whether a focused text field took it, so a
/// listener reads a stored answer and never walks the focused element's
/// ancestors. It notifies on every change to any key, so a listener filters
/// by its own key and rebuilds only when that key flips.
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

  /// The character each held key typed at its press, for the keys that typed
  /// one while the source watched.
  final Map<LogicalKeyboardKey, String> _typedByKey = {};

  /// The held keys a focused text field took, as decided at each key's press,
  /// whatever the focus does afterwards.
  final Set<LogicalKeyboardKey> _fieldKeys = {};

  /// The keys held before the first listener whose answer the end of that
  /// frame settles.
  final Set<LogicalKeyboardKey> _seededKeys = {};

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

  /// The keys held down now that no focused text field took.
  Set<LogicalKeyboardKey> get keysOutsideFields => value.difference(_fieldKeys);

  /// The characters the keys of [keysOutsideFields] typed, which a cap of a
  /// typed character matches as a shortcut scope does.
  Iterable<String> get typedOutsideFields =>
      keysOutsideFields.map((key) => _typedByKey[key]).nonNulls;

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
  /// build, so the seeded keys count as a field's until the end of that frame
  /// tells whether one has the focus.
  void _start() {
    _down = _keyboardRecord();
    _seededKeys.addAll(_down);
    if (!_down.any(_commandingKeys.contains)) {
      _fieldKeys.addAll(_down.where(_typesByItself));
    }
    HardwareKeyboard.instance.addHandler(_onKey);
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
    // A field that autofocuses in this frame takes the focus in a microtask
    // queued during the build, so the settling queues behind it.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(_settleSeededKeys),
    );
  }

  /// Whether [key], with no event to read a character from, goes to a text
  /// field: Shift, Space, Enter, Tab, or a label of one printed character.
  static bool _typesByItself(LogicalKeyboardKey key) =>
      _shiftKeys.contains(key) ||
      keyTypesText(key, key.keyLabel.length == 1 ? key.keyLabel : null);

  void _settleSeededKeys() {
    if (!_isWatching || primaryFocusInEditableText()) return;
    final freed = _fieldKeys.intersection(_seededKeys);
    if (freed.isEmpty) return;
    _fieldKeys.removeAll(freed);
    _notify();
  }

  /// Decides whether a focused text field takes the key of [event]: with no
  /// control, option, or command down, a key that types text, or Shift, which
  /// leads a capital letter. A held Shift stays with the field only while the
  /// field keeps each key pressed after it, by typing it or by handling it as
  /// it does an arrow; any other key frees it, as [event] may then run a
  /// shortcut with Shift.
  void _decide(KeyEvent event) {
    final key = event.logicalKey;
    final isShift = _shiftKeys.contains(key);
    final isCommanded =
        _commandingKeys.contains(key) || _down.any(_commandingKeys.contains);
    final isTaken =
        (isShift || keyTypesText(key, event.character)) &&
        !isCommanded &&
        primaryFocusInEditableText();
    if (isTaken) {
      _fieldKeys.add(key);
    } else {
      _fieldKeys.remove(key);
    }
    if (isShift) return;
    final shifts = _down.where(_shiftKeys.contains);
    if (isTaken || (!isCommanded && focusedFieldHandles(event))) {
      _fieldKeys.addAll(shifts);
    } else {
      _fieldKeys.removeAll(shifts);
    }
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
    _typedByKey.clear();
    _fieldKeys.clear();
    _seededKeys.clear();
  }

  void _stopWhenUnheard() {
    if (!hasListeners) _stop();
  }

  /// Adds a key on its press and drops it on its release; a repeat adds no
  /// key, yet tells the character of a key held since before the first
  /// listener. Returns false, so the event goes on as if nothing listened.
  ///
  /// The keyboard runs this before the focus dispatches the event, so a key
  /// that moves the focus into a field was not that field's.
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
    if (event is KeyDownEvent) {
      _seededKeys.remove(key);
      _keepTyped(event);
      _decide(event);
      _set({..._down, key});
    } else if (event is KeyUpEvent) {
      _seededKeys.remove(key);
      _typedByKey.remove(key);
      _fieldKeys.remove(key);
      if (_down.contains(key)) _set(_down.difference({key}));
    } else if (_seededKeys.contains(key)) {
      // A key held since before the first listener tells its character only
      // by a repeat.
      var changed = _keepTyped(event);
      if (!_fieldKeys.contains(key) && keyTypesText(key, event.character)) {
        _decide(event);
        changed = changed || _fieldKeys.contains(key);
      }
      if (changed) _notify();
    }
    return false;
  }

  /// Keeps the character [event] typed, and answers whether it changed.
  bool _keepTyped(KeyEvent event) {
    final character = event.character;
    if (character == null || _typedByKey[event.logicalKey] == character) {
      return false;
    }
    _typedByKey[event.logicalKey] = character;
    return true;
  }

  void _onLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || _down.isEmpty) return;
    _clearedKeys = {..._clearedKeys, ..._down};
    _typedByKey.clear();
    _fieldKeys.clear();
    _seededKeys.clear();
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
