import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Whether primary focus is inside an [EditableText].
///
/// Text-editing shortcuts sit at the app root, so a key binding between a
/// text field and the root would take Home, End, arrows, and letters from
/// it. A key handler returns early while this holds, so the key reaches the
/// text field. `StratumInkWell` does so for `shortcuts` bindings without a
/// control, meta, or alt modifier, and the layouts' focus groups and
/// keyboard scrolling do so for their keys.
bool primaryFocusInEditableText() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Whether a text field takes [key], which types [character], as text: a key
/// that prints a character, Space included, or Enter or Tab. Enter types a
/// newline or submits through text input, and Tab moves focus on.
///
/// The field keeps such a key only with no control, option, or command held.
bool keyTypesText(LogicalKeyboardKey key, String? character) =>
    key == LogicalKeyboardKey.space ||
    _textInputKeys.contains(key) ||
    (character != null &&
        character.replaceAll(_controlCharacters, '').isNotEmpty);

final Set<LogicalKeyboardKey> _textInputKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.tab,
};

final _controlCharacters = RegExp(r'[\x00-\x1F\x7F]');
