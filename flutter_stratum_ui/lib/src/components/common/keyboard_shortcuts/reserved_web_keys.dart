import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';

/// Overrides whether the app runs on the web, so a VM test reaches both
/// paths; null reads [kIsWeb].
@visibleForTesting
bool? debugIsWebOverride;

/// The key a browser keeps from the page among [keys], else null.
///
/// On the web, command or control with W, T, N, or Q, Shift held or not,
/// never reaches the page. Off the web nothing is reserved.
@internal
StratumKey? reservedWebKeyOf(List<StratumKey> keys, {required bool isWeb}) {
  if (!isWeb) return null;
  final modifiers = {
    for (final key in keys)
      if (key.isModifier) key.matchIdentity(),
  }..remove(LogicalKeyboardKey.shift);
  final holdsCommandOrControl =
      modifiers.length == 1 &&
      (modifiers.contains(LogicalKeyboardKey.control) ||
          modifiers.contains(LogicalKeyboardKey.meta));
  if (!holdsCommandOrControl) return null;
  for (final key in keys) {
    if (!key.isModifier && _reservedLetters.contains(key.matchIdentity())) {
      return key;
    }
  }
  return null;
}

/// The key of [keys] the browser keeps from the page on the platform this
/// app runs on, else null.
@internal
StratumKey? reservedWebKey(List<StratumKey> keys) =>
    reservedWebKeyOf(keys, isWeb: debugIsWebOverride ?? kIsWeb);

/// Whether [keys] are reserved on the platform this app runs on.
@internal
bool isReservedWebShortcut(List<StratumKey> keys) =>
    reservedWebKey(keys) != null;

final Set<Object> _reservedLetters = {
  'w',
  't',
  'n',
  'q',
  LogicalKeyboardKey.keyW,
  LogicalKeyboardKey.keyT,
  LogicalKeyboardKey.keyN,
  LogicalKeyboardKey.keyQ,
};
