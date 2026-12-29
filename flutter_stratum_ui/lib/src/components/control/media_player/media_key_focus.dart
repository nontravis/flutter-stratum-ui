import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart'
    show isFocusInMenuUnder;
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';

/// Whether the focus under [node] is one a person moved there with keys, which
/// keeps open what a mouse that leaves would close.
///
/// The focus ring alone does not tell: it also comes up on a control that a
/// click left the focus on, at the next key of any kind, and as Escape gives
/// the focus back from a menu that a click opened.
///
/// Internal: no barrel exports this file.
@internal
class MediaKeyFocus extends ChangeNotifier {
  /// Focus that is under [node] from the start counts while its ring shows.
  new(this.node) : _isMoved = _isRinged {
    FocusManager.instance.addListener(_read);
    FocusVisibility.instance.addListener(_read);
    HardwareKeyboard.instance.addHandler(_noteKey);
  }

  // MARK: - Properties

  static final Set<LogicalKeyboardKey> _moveKeys = {
    LogicalKeyboardKey.tab,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  final FocusNode node;

  /// Whether keys made the last move of the focus, with no press since.
  bool _isMoved;

  /// Whether a key that moves the focus is being handled now.
  bool _isMoveKey = false;

  FocusNode? _last = FocusManager.instance.primaryFocus;

  bool get isOn => node.hasFocus && _isMoved;

  // MARK: - Lifecycle

  @override
  void dispose() {
    FocusManager.instance.removeListener(_read);
    FocusVisibility.instance.removeListener(_read);
    HardwareKeyboard.instance.removeHandler(_noteKey);
    super.dispose();
  }

  // MARK: - Private Methods

  static bool get _isRinged =>
      FocusVisibility.instance.showsRing(FocusType.focusedVisible);

  /// A key counts only for the move it makes itself. The focus moves in the
  /// microtask that the key's own handling asks for, which comes after the
  /// first one here and before the second.
  bool _noteKey(KeyEvent event) {
    if (event is! KeyUpEvent && _moveKeys.contains(event.logicalKey)) {
      _isMoveKey = true;
      scheduleMicrotask(() => scheduleMicrotask(() => _isMoveKey = false));
    }
    return false;
  }

  void _read() {
    final focused = FocusManager.instance.primaryFocus;
    if (!_isRinged) {
      _isMoved = false;
    } else if (focused != _last && _isMoveKey && !_isInMenu) {
      _isMoved = true;
    }
    _last = focused;
    // [node] can come around a focus that never moves, which only [isOn] tells.
    notifyListeners();
  }

  /// Whether the focus is in a menu under [node], whose rows keys move over
  /// while the control below keeps the focus it had.
  bool get _isInMenu {
    final context = node.context;
    return context != null && isFocusInMenuUnder(context);
  }
}
