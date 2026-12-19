import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/hardware_keyboard_presence.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_choices.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/text_entry_guard.dart';

/// What a scope and a component read for one shortcut.
@internal
@immutable
final class ResolvedShortcut {
  const new({
    required this.keys,
    required this.canRun,
    required this.isDeclared,
    required this.capsDisabled,
    this.showsCaps = true,
    this.run,
  });

  /// The keys pressed together, resolved for the platform.
  final List<StratumKey> keys;

  /// Whether a scope above declares the shortcut and it is enabled.
  final bool canRun;

  /// Whether a scope above declares the shortcut's id, turned off or not.
  final bool isDeclared;

  /// Whether the caps show: the hint visibility lets them, a scope above
  /// declares the shortcut, and the keys are bound.
  final bool showsCaps;

  /// Whether the caps take the disabled look: the shortcut is disabled.
  final bool capsDisabled;

  /// Runs the shortcut as its keys would; null when it cannot run.
  final VoidCallback? run;
}

/// Resolves [shortcut] against the nearest scope above [context] that
/// declares its id; that declaration's keys and action win.
///
/// The EndUser's choice for the id, else the app's override, replaces the
/// keys; one that turns the shortcut off leaves it unable to run, with no
/// keys and its caps hidden. One no scope above declares cannot run and
/// hides its caps too. Otherwise the caps show as the setup's hint
/// visibility lets them; with no setup above, as under `auto` at this build.
@internal
ResolvedShortcut resolveShortcut(
  BuildContext context,
  StratumKeyboardShortcut shortcut,
) {
  final overridden = overriddenShortcut(
    shortcut,
    ShortcutSetup.overridesOf(context),
    ShortcutSetup.maybeChoicesOf(context),
  );
  final link = ShortcutLinkScope.of(context);
  final isDeclared = link?.declaresInChain(shortcut.id) ?? false;
  if (overridden == null) {
    return ResolvedShortcut(
      keys: const [],
      canRun: false,
      isDeclared: isDeclared,
      showsCaps: false,
      capsDisabled: shortcut.disabled,
    );
  }
  final runner = link?.find(
    (declared) => declared.where((s) => s.id == shortcut.id).lastOrNull,
  );
  final declared = runner?.shortcut ?? overridden;
  final isReserved = isReservedWebShortcut(declared.keys);
  final canRun = runner != null && !declared.disabled && !isReserved;
  return ResolvedShortcut(
    keys: _resolvedKeys(declared.keys),
    canRun: canRun,
    isDeclared: isDeclared,
    showsCaps: runner != null && !isReserved && _showsHints(context),
    capsDisabled: declared.disabled,
    run: canRun ? runner.run : null,
  );
}

bool _showsHints(BuildContext context) =>
    ShortcutSetup.maybeShowsHintsOf(context) ??
    HardwareKeyboardPresence.instance.showsHintsUnder(.auto);

List<StratumKey> _resolvedKeys(List<StratumKey> keys) => [
  for (final key in keys) key.resolvedFor(defaultTargetPlatform),
];

/// [shortcut] with the keys its id binds on this platform: the EndUser's
/// choice in [choices], else the override in [overrides], else its own;
/// null when the one that applies turns it off.
@internal
StratumKeyboardShortcut? overriddenShortcut(
  StratumKeyboardShortcut shortcut,
  Map<String, StratumShortcutOverride> overrides, [
  StratumShortcutChoices? choices,
]) {
  final override = choices?.choiceOf(shortcut.id) ?? overrides[shortcut.id];
  if (override == null) return shortcut;
  final keys = override.keysFor(defaultTargetPlatform, shortcut.keys);
  return keys == null ? null : shortcut.copyWith(keys: keys);
}

/// Whether [a] and [b] match the same key presses: equal modifiers and an
/// equal character key, primary resolved, labels and character case ignored.
///
/// Shift counts beside every key but a symbol, which matches the character
/// typed with or without it.
@internal
bool shortcutKeysAreEqual(List<StratumKey> a, List<StratumKey> b) =>
    setEquals(_identitiesOf(a), _identitiesOf(b));

Set<Object> _identitiesOf(List<StratumKey> keys) => {
  for (final key in keys)
    if (!key.isModifier) key.matchIdentity(),
  ..._modifiersThatCount(keys),
};

/// The modifiers of [keys] a press must hold: Shift only when [_countsShift].
Set<Object> _modifiersThatCount(List<StratumKey> keys) => {
  for (final key in keys)
    if (key.isModifier) key.matchIdentity(),
}..removeWhere((key) => key == LogicalKeyboardKey.shift && !_countsShift(keys));

/// Whether a press of [keys] must match Shift: true beside every key but a
/// symbol, which the character typed matches with Shift held or not.
bool _countsShift(List<StratumKey> keys) =>
    !keys.any((key) => key.isTypedSymbol);

/// One link of the chain of scopes above a context: a scope's own shortcuts,
/// or a bridge to the chain above the widget that opened a sheet.
///
/// A scope's link notifies its listeners, the bridges below its opener, once
/// the frame that changed its chain ends.
@internal
final class ShortcutLink with ChangeNotifier {
  /// A scope's link; [shortcuts] reads the declarations as they bind, and
  /// [declares] whether the scope declares an id at all.
  new scope({
    required ValueGetter<ShortcutLink?> parent,
    required ValueGetter<List<StratumKeyboardShortcut>> shortcuts,
    required bool Function(String id) declares,
  }) : _parent = parent,
       _shortcuts = shortcuts,
       _declares = declares,
       _onBridgedRun = null;

  /// A bridge's link; [onRun] runs after a shortcut found through it runs.
  new bridge({
    required ValueGetter<ShortcutLink?> parent,
    required VoidCallback onRun,
  }) : _parent = parent,
       _shortcuts = _noShortcuts,
       _declares = _declaresNothing,
       _onBridgedRun = onRun;

  final ValueGetter<ShortcutLink?> _parent;
  final ValueGetter<List<StratumKeyboardShortcut>> _shortcuts;
  final bool Function(String id) _declares;
  final VoidCallback? _onBridgedRun;

  static List<StratumKeyboardShortcut> _noShortcuts() => const [];

  static bool _declaresNothing(String id) => false;

  bool _isDisposed = false;

  /// The declarations of each scope from this link up, nearest first, as the
  /// last build published them.
  List<List<StratumKeyboardShortcut>> get chain => _chain;
  List<List<StratumKeyboardShortcut>> _chain = const [];
  bool _hasChain = false;

  /// Records [chain]; when it differs from the last one, tells the listeners
  /// once this frame ends, as a listener may sit in a subtree built later.
  void publishChain(List<List<StratumKeyboardShortcut>> chain) {
    final isChange = _hasChain && !chainsAreEqual(_chain, chain);
    _chain = chain;
    _hasChain = true;
    if (!isChange) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// The links from this one up, this one first.
  Iterable<ShortcutLink> _selfAndAbove() sync* {
    for (ShortcutLink? link = this; link != null; link = link._parent()) {
      yield link;
    }
  }

  /// Whether this link or one above declares [id], turned off or not.
  bool declaresInChain(String id) =>
      _selfAndAbove().any((link) => link._declares(id));

  /// The first shortcut [pick] chooses, nearest link first, as a runner.
  ///
  /// With [walks] false only this link's own shortcuts count; with [visit]
  /// given, it says for each link whether its shortcuts count.
  ShortcutRunner? find(
    StratumKeyboardShortcut? Function(List<StratumKeyboardShortcut> shortcuts)
    pick, {
    bool walks = true,
    ShortcutLinkVisit Function(ShortcutLink link)? visit,
  }) {
    final bridgedRuns = <VoidCallback>[];
    for (ShortcutLink? link = this; link != null; link = link._parent()) {
      final visiting = visit?.call(link) ?? ShortcutLinkVisit.tries;
      if (visiting == ShortcutLinkVisit.stops) return null;
      final picked = visiting == ShortcutLinkVisit.tries
          ? pick(link._shortcuts())
          : null;
      if (picked != null) return ShortcutRunner._(picked, bridgedRuns);
      if (!walks) return null;
      final onRun = link._onBridgedRun;
      if (onRun != null) bridgedRuns.add(onRun);
    }
    return null;
  }

  /// Runs the shortcut [event] presses, and answers whether one matched.
  ///
  /// A scope matches its own shortcuts, as the event bubbles through each
  /// scope in turn; a bridge matches the chain it reaches. A held key repeats
  /// nothing, yet the repeat goes no further. A disabled match runs nothing
  /// and keeps every outer scope from the keys, while the platform still
  /// sees them. A focused text field keeps the keys it types or handles.
  KeyEventResult handleKey(KeyEvent event) =>
      _handleKey(event, walks: _onBridgedRun != null);

  /// Runs the shortcut [event] presses as [handleKey] does, matching each
  /// link from this one up, nearest first, as [visit] lets it.
  KeyEventResult handleKeyAlongChain(
    KeyEvent event,
    ShortcutLinkVisit Function(ShortcutLink link) visit,
  ) => _handleKey(event, walks: true, visit: visit);

  KeyEventResult _handleKey(
    KeyEvent event, {
    required bool walks,
    ShortcutLinkVisit Function(ShortcutLink link)? visit,
  }) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final runner = find(
      (shortcuts) => shortcuts
          .where(
            (s) =>
                !isReservedWebShortcut(s.keys) && _isPressedBy(s.keys, event),
          )
          .lastOrNull,
      walks: walks,
      visit: visit,
    );
    if (runner == null) return KeyEventResult.ignored;
    if (_isTextFieldKey(event)) return KeyEventResult.ignored;
    if (runner.shortcut.disabled) return KeyEventResult.skipRemainingHandlers;
    if (event is KeyDownEvent) runner.run();
    return KeyEventResult.handled;
  }
}

/// What a walk up the chain does at one link.
@internal
enum ShortcutLinkVisit {
  /// Matches the link's shortcuts.
  tries,

  /// Goes on past the link without matching its shortcuts.
  passes,

  /// Ends the walk before the link.
  stops,
}

/// The id of a shortcut other than [id] whose keys equal [keys], held in one
/// of [scopes] that declares [id] or in a scope above or below one; else
/// null.
///
/// Reads each scope's keys as they bind, so a shortcut turned off holds
/// none. Above and below follow the links, so a sheet's scope sits below
/// the scope of the widget that opened it.
@internal
String? shortcutHoldingKeys(
  String id,
  List<StratumKey> keys,
  Set<ShortcutLink> scopes,
) {
  final declaring = scopes.where((link) => link._declares(id));
  final related = {
    for (final scope in declaring) ...[
      ...scope._selfAndAbove(),
      ...scopes.where((link) => link._selfAndAbove().contains(scope)),
    ],
  };
  for (final link in related) {
    for (final shortcut in link._shortcuts()) {
      if (shortcut.id != id && shortcutKeysAreEqual(shortcut.keys, keys)) {
        return shortcut.id;
      }
    }
  }
  return null;
}

/// A found shortcut, with what closes once it runs.
@internal
final class ShortcutRunner {
  new _(this.shortcut, this._bridgedRuns);

  /// The declaration found.
  final StratumKeyboardShortcut shortcut;

  final List<VoidCallback> _bridgedRuns;

  /// Closes every open menu and each sheet bridged on the way, then runs the
  /// action.
  void run() {
    OverlayRegistry.instance.dismissMenus();
    for (final onRun in _bridgedRuns) {
      onRun();
    }
    shortcut.onInvoked();
  }
}

/// Publishes a [ShortcutLink] to the subtree.
@internal
class ShortcutLinkScope extends InheritedWidget {
  const new({
    super.key,
    required this.link,
    required this.chain,
    required super.child,
  });

  final ShortcutLink link;

  /// The declarations of each scope from the link up, nearest first; a change
  /// in any of them rebuilds the dependents.
  final List<List<StratumKeyboardShortcut>> chain;

  /// The nearest link above [context], else null; [context] depends on it.
  static ShortcutLink? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShortcutLinkScope>()?.link;

  /// The nearest link above [context], else null, with no dependency.
  static ShortcutLink? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShortcutLinkScope>()?.link;

  @override
  bool updateShouldNotify(ShortcutLinkScope oldWidget) =>
      link != oldWidget.link || !chainsAreEqual(chain, oldWidget.chain);
}

/// Whether two scope chains hold equal declarations, scope by scope.
@internal
bool chainsAreEqual(
  List<List<StratumKeyboardShortcut>> a,
  List<List<StratumKeyboardShortcut>> b,
) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!listEquals(a[i], b[i])) return false;
  }
  return true;
}

/// Whether [event] presses [keys]: its key, or the character it types, is
/// their character key, and the held control, option, and command modifiers
/// are exactly theirs. Shift must match too, unless [_countsShift] leaves it
/// out beside a symbol, as the character typed carries it.
bool _isPressedBy(List<StratumKey> keys, KeyEvent event) {
  final characterKeys = keys.where((key) => !key.isModifier);
  final isTrigger =
      characterKeys.isNotEmpty &&
      characterKeys.every(
        (key) =>
            key.isDownIn({event.logicalKey}) || key.isTypedAs(event.character),
      );
  if (!isTrigger) return false;
  final keyboard = HardwareKeyboard.instance;
  return setEquals({
    ..._heldModifiers(keyboard),
    if (_countsShift(keys) && keyboard.isShiftPressed) LogicalKeyboardKey.shift,
  }, _modifiersThatCount(keys));
}

/// The held modifiers that count, Shift left out.
Set<Object> _heldModifiers(HardwareKeyboard keyboard) => {
  if (keyboard.isControlPressed) LogicalKeyboardKey.control,
  if (keyboard.isAltPressed) LogicalKeyboardKey.alt,
  if (keyboard.isMetaPressed) LogicalKeyboardKey.meta,
};

/// Whether a focused text field keeps [event]: a key that prints a character,
/// Enter, or Tab with no control, option, or command held, or a key an action
/// the field declares handles.
///
/// The text-editing bindings sit at the app root, above every scope, so the
/// scope leaves the key unhandled for them to run it in the field.
bool _isTextFieldKey(KeyEvent event) {
  if (!primaryFocusInEditableText()) return false;
  final typesIntoField =
      (_printsCharacter(event) || _textInputKeys.contains(event.logicalKey)) &&
      _heldModifiers(HardwareKeyboard.instance).isEmpty;
  return typesIntoField || _fieldHandles(event);
}

/// Keys a field takes with no modifier though they print nothing: Enter types
/// a newline or submits through text input, and Tab moves focus on.
final Set<LogicalKeyboardKey> _textInputKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.tab,
};

final _controlCharacters = RegExp(r'[\x00-\x1F\x7F]');

/// Whether [event] prints a character, Space included.
bool _printsCharacter(KeyEvent event) {
  if (event.logicalKey == LogicalKeyboardKey.space) return true;
  final character = event.character;
  return character != null &&
      character.replaceAll(_controlCharacters, '').isNotEmpty;
}

/// Whether the binding that runs [event] in the focused field, nearest
/// `Shortcuts` first as the framework's dispatch picks it, reaches an action
/// the field itself declares.
///
/// An action declared above the field, such as an app's own or focus
/// traversal, leaves the key to the scope, which sits nearer the field.
bool _fieldHandles(KeyEvent event) {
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
