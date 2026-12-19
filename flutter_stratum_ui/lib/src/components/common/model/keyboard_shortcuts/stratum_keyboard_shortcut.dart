import 'dart:ui' show VoidCallback;

import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_keyboard_shortcut.freezed.dart';

/// One keyboard shortcut: the keys that run [onInvoked].
///
/// The same [keys] bind the shortcut and draw its key-cap hints.
@valueModel
class StratumKeyboardShortcut with _$StratumKeyboardShortcut {
  /// Declares a shortcut named [id] that [keys] press together.
  ///
  /// [id] is unique within a scope. [keys] hold exactly one key other than
  /// the modifiers, such as a character or Escape. [disabled] keeps the keys
  /// from running anything, an outer scope's shortcut included, and dims
  /// every cap that shows them.
  new({
    required this.id,
    required this.keys,
    required this.onInvoked,
    this.disabled = false,
  }) : assert(id != '', 'id must not be empty'),
       assert(keys.isNotEmpty, 'keys must not be empty'),
       assert(
         keys.where((key) => !key.isModifier).length == 1,
         'keys must hold exactly one key other than the modifiers',
       );

  /// Names the shortcut within its scope.
  final String id;

  /// The keys pressed together, each drawn as one key cap.
  final List<StratumKey> keys;

  /// Runs when the keys are pressed.
  final VoidCallback onInvoked;

  /// True: the keys run nothing, outer scopes included, and the caps that
  /// show them take the disabled look.
  final bool disabled;
}
