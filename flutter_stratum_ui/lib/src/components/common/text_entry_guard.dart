import 'package:flutter/foundation.dart';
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
@internal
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

/// Whether the binding that runs [event] in the focused field, nearest
/// `Shortcuts` first as the framework's dispatch picks it, reaches an action
/// the field itself declares.
///
/// An action declared above the field, such as an app's own or focus
/// traversal, leaves the key to the scope, which sits nearer the field.
///
/// Walks the focused element's ancestors, so call it from a key handler,
/// never from a build.
@internal
bool focusedFieldHandles(KeyEvent event) {
  final fieldContext = FocusManager.instance.primaryFocus?.context;
  final aboveField = _aboveEditableText(fieldContext);
  if (fieldContext == null || aboveField == null) return false;
  Intent? intent;
  fieldContext.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is Shortcuts) {
      intent = _enabledIntent(widget.shortcuts, event, fieldContext);
    }
    return intent == null;
  });
  final found = intent;
  if (found == null) return false;
  return Actions.maybeFind<Intent>(fieldContext, intent: found) !=
      Actions.maybeFind<Intent>(aboveField, intent: found);
}

/// The parent of the [EditableText] that holds [fieldContext], else null.
BuildContext? _aboveEditableText(BuildContext? fieldContext) {
  final editable = fieldContext
      ?.findAncestorStateOfType<EditableTextState>()
      ?.context;
  BuildContext? parent;
  editable?.visitAncestorElements((element) {
    parent = element;
    return false;
  });
  return parent;
}

/// The intent of the first binding of [shortcuts] that accepts [event], when
/// its action is enabled from [fieldContext]; else null.
Intent? _enabledIntent(
  Map<ShortcutActivator, Intent> shortcuts,
  KeyEvent event,
  BuildContext fieldContext,
) {
  for (final MapEntry(key: activator, value: intent) in shortcuts.entries) {
    if (!_accepts(activator, event)) continue;
    final action = Actions.maybeFind<Intent>(fieldContext, intent: intent);
    if (action == null) return null;
    final isEnabled = action is ContextAction<Intent>
        ? action.isEnabled(intent, fieldContext)
        : action.isEnabled(intent);
    return isEnabled ? intent : null;
  }
  return null;
}

bool _accepts(ShortcutActivator activator, KeyEvent event) =>
    (activator.triggers?.contains(event.logicalKey) ?? true) &&
    activator.accepts(event, HardwareKeyboard.instance);
