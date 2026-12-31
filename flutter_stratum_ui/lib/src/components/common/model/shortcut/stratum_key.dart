import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/primary_key.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_key.freezed.dart';

/// One hardware key a shortcut cap names.
///
/// A [label] replaces the cap's visible text and spoken name; it never
/// changes which hardware key the cap matches.
@valueModel
sealed class StratumKey with _$StratumKey {
  /// The Shift key, on either side.
  @Assert('label == null || label.length > 0', 'label must not be empty')
  const factory shift({String? label}) = _ShiftKey;

  /// The Control key, on either side.
  @Assert('label == null || label.length > 0', 'label must not be empty')
  const factory control({String? label}) = _ControlKey;

  /// The Option (Alt) key, on either side.
  @Assert('label == null || label.length > 0', 'label must not be empty')
  const factory option({String? label}) = _OptionKey;

  /// The Command (Meta) key, on either side.
  @Assert('label == null || label.length > 0', 'label must not be empty')
  const factory command({String? label}) = _CommandKey;

  /// The primary shortcut modifier: Command on macOS and iOS, Control on
  /// every other platform.
  ///
  /// It reads [defaultTargetPlatform] when drawn or matched, so one
  /// declaration serves every platform.
  @Assert('label == null || label.length > 0', 'label must not be empty')
  const factory primary({String? label}) = _PrimaryKey;

  /// A key that [character] names, such as `K` or an alias like `Esc`.
  ///
  /// [logicalKey] names the hardware key when [character] alone cannot, such
  /// as `slash` for `?` or `numpad1` for a keypad `1`.
  @Assert('character.length > 0', 'character must not be empty')
  @Assert('label == null || label.length > 0', 'label must not be empty')
  const factory character(
    String character, {
    LogicalKeyboardKey? logicalKey,
    String? label,
  }) = _CharacterKey;

  const new _();

  /// The key [code] names, as [storageCode] wrote it; null for a code it
  /// never writes.
  @internal
  static StratumKey? fromStorageCode(String code) {
    final parts = code.split(_codeSeparator).map(_decodePart).toList();
    if (parts.contains(null)) return null;
    return switch (parts.cast<String>()) {
      [final kind, final label] => _modifierNamed(kind, _labelOf(label)),
      ['character', final label, final character, final keyId]
          when character.isNotEmpty =>
        _characterKeyOf(character, keyId, _labelOf(label)),
      _ => null,
    };
  }

  /// One text that names this key, its label included, for storage;
  /// [fromStorageCode] reads it back. Primary stays primary.
  @internal
  String storageCode() => [
    ...switch (this) {
      _ShiftKey() => ['shift', label ?? ''],
      _ControlKey() => ['control', label ?? ''],
      _OptionKey() => ['option', label ?? ''],
      _CommandKey() => ['command', label ?? ''],
      _PrimaryKey() => ['primary', label ?? ''],
      _CharacterKey(:final character, :final logicalKey) => [
        'character',
        label ?? '',
        character,
        '${logicalKey?.keyId ?? ''}',
      ],
    },
  ].map(Uri.encodeComponent).join(_codeSeparator);

  /// The key this one stands for on [platform]: primary turns into command or
  /// control, keeping its label; every other key returns itself.
  @internal
  StratumKey resolvedFor(TargetPlatform platform) => switch (this) {
    _PrimaryKey(:final label) =>
      primaryIsCommand(platform)
          ? StratumKey.command(label: label)
          : StratumKey.control(label: label),
    _ => this,
  };

  /// Whether this is a modifier key, primary included.
  @internal
  bool get isModifier => this is! _CharacterKey;

  /// Whether this is a character key for one printable symbol, such as `?`
  /// or `+`, which a press matches by the character typed, so Shift never
  /// counts beside it.
  ///
  /// A letter of any script, a digit, an alias, and a named key such as `F5`,
  /// drawn as a glyph through its `logicalKey` or not, are not symbols: Shift
  /// turns each into another shortcut.
  @internal
  bool get isTypedSymbol => switch (this) {
    _CharacterKey(:final character, :final logicalKey) =>
      _aliasOf(character) == null &&
          _symbol.hasMatch(character) &&
          (logicalKey == null || _typesSymbol(logicalKey, character)),
    _ => false,
  };

  /// What two keys share when they match the same hardware key: the
  /// modifier's either-side key, else the character key's logical key or its
  /// lower-case text. The label never counts.
  @internal
  Object matchIdentity() => switch (this) {
    _ShiftKey() => LogicalKeyboardKey.shift,
    _ControlKey() => LogicalKeyboardKey.control,
    _OptionKey() => LogicalKeyboardKey.alt,
    _CommandKey() => LogicalKeyboardKey.meta,
    _PrimaryKey() => resolvedFor(defaultTargetPlatform).matchIdentity(),
    _CharacterKey(:final character, :final logicalKey) =>
      logicalKey ?? _aliasOf(character)?.logicalKey ?? character.toLowerCase(),
  };

  /// Whether this is a character key whose character is [typed], case
  /// ignored, as a key with Shift held types `?` for a `?` key.
  /// Whether the keys [down], which typed [typed], hold this key: by its own
  /// key, or by a character it names. The scopes match a shortcut's key and
  /// the caps follow theirs by it.
  @internal
  bool isHeldBy(Set<LogicalKeyboardKey> down, Iterable<String?> typed) =>
      isDownIn(down) || typed.any(isTypedAs);

  @internal
  bool isTypedAs(String? typed) => switch (this) {
    _CharacterKey(:final character) =>
      typed != null && typed.toLowerCase() == character.toLowerCase(),
    _ => false,
  };

  /// The compact cap's text: the label, else the modifier glyph or the
  /// character.
  @internal
  String glyph() =>
      label ??
      switch (this) {
        _ShiftKey() => '⇧',
        _ControlKey() => '⌃',
        _OptionKey() => '⌥',
        _CommandKey() => '⌘',
        _PrimaryKey() => resolvedFor(defaultTargetPlatform).glyph(),
        _CharacterKey(:final character) => character,
      };

  /// The symbol a cap draws as an icon in place of text: a modifier, arrow,
  /// return, or backspace symbol. Null for every other text.
  @internal
  String? iconSymbol() => iconSymbolOf(glyph());

  /// [text] when it is a symbol a cap draws as an icon, else null.
  @internal
  static String? iconSymbolOf(String text) =>
      _iconSymbols.contains(text) ? text : null;

  /// A large cap's word: the label exactly as given, else the built-in
  /// modifier word in lower case, else the character.
  @internal
  String word(StratumLabels labels) =>
      label ??
      switch (this) {
        _CharacterKey(:final character) => character,
        _ShiftKey() ||
        _ControlKey() ||
        _OptionKey() ||
        _CommandKey() ||
        _PrimaryKey() => spokenName(labels).toLowerCase(),
      };

  /// What a screen reader reads: the label, else the built-in modifier or
  /// alias word as is, else the character.
  @internal
  String spokenName(StratumLabels labels) =>
      label ??
      switch (this) {
        _CharacterKey(:final character) =>
          _aliasOf(character)?.word(labels) ?? character,
        _ShiftKey() => labels.shiftKeyName,
        _ControlKey() => labels.controlKeyName,
        _OptionKey() => labels.optionKeyName,
        _CommandKey() => labels.commandKeyName,
        _PrimaryKey() => resolvedFor(defaultTargetPlatform).spokenName(labels),
      };

  /// Whether a hardware key this cap matches is in [down].
  ///
  /// A modifier matches either side; a character matches a key whose label
  /// is that character, case ignored, the key its alias maps to, or the
  /// `logicalKey` it was given.
  bool isDownIn(Set<LogicalKeyboardKey> down) => switch (this) {
    _ShiftKey() => _hasEither(
      down,
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.shiftRight,
    ),
    _ControlKey() => _hasEither(
      down,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.controlRight,
    ),
    _OptionKey() => _hasEither(
      down,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.altRight,
    ),
    _CommandKey() => _hasEither(
      down,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.metaRight,
    ),
    _PrimaryKey() => resolvedFor(defaultTargetPlatform).isDownIn(down),
    _CharacterKey(:final character, :final logicalKey) => _characterIsDownIn(
      down,
      character,
      logicalKey,
    ),
  };
}

/// The modifier [kind] names in a storage code, else null.
StratumKey? _modifierNamed(String kind, String? label) => switch (kind) {
  'shift' => StratumKey.shift(label: label),
  'control' => StratumKey.control(label: label),
  'option' => StratumKey.option(label: label),
  'command' => StratumKey.command(label: label),
  'primary' => StratumKey.primary(label: label),
  _ => null,
};

/// The character key of a storage code; null when [keyId] is not a number.
StratumKey? _characterKeyOf(String character, String keyId, String? label) {
  if (keyId.isEmpty) return StratumKey.character(character, label: label);
  final id = int.tryParse(keyId);
  if (id == null) return null;
  return StratumKey.character(
    character,
    logicalKey: LogicalKeyboardKey(id),
    label: label,
  );
}

/// A stored label, null when the code holds none.
String? _labelOf(String stored) => stored.isEmpty ? null : stored;

/// A `%` that two hex digits do not follow, which [Uri.decodeComponent]
/// refuses.
final _brokenEscape = RegExp('%(?![0-9A-Fa-f]{2})');

/// One part of a storage code decoded, null when its escapes are broken.
String? _decodePart(String part) {
  if (_brokenEscape.hasMatch(part)) return null;
  try {
    return Uri.decodeComponent(part);
  } on FormatException {
    return null;
  }
}

/// Splits the parts of a storage code; [Uri.encodeComponent] escapes it
/// inside a part.
const _codeSeparator = ':';

/// The texts a cap draws as an icon, since the default mono font has none.
const _iconSymbols = {'⌘', '⇧', '⌥', '⌃', '↑', '↓', '←', '→', '↵', '⌫'};

final _symbol = RegExp(r'^[\p{P}\p{S}]$', unicode: true);

/// The symbol each keypad key types, whose own label is a name such as
/// "Numpad Add".
final _keypadSymbols = <LogicalKeyboardKey, String>{
  LogicalKeyboardKey.numpadAdd: '+',
  LogicalKeyboardKey.numpadSubtract: '-',
  LogicalKeyboardKey.numpadMultiply: '*',
  LogicalKeyboardKey.numpadDivide: '/',
  LogicalKeyboardKey.numpadDecimal: '.',
  LogicalKeyboardKey.numpadComma: ',',
  LogicalKeyboardKey.numpadEqual: '=',
};

bool _typesSymbol(LogicalKeyboardKey key, String character) =>
    _symbol.hasMatch(key.keyLabel) || _keypadSymbols[key] == character;

bool _characterIsDownIn(
  Set<LogicalKeyboardKey> down,
  String character,
  LogicalKeyboardKey? logicalKey,
) {
  if (down.contains(logicalKey)) return true;
  final alias = _aliasOf(character);
  if (alias != null && down.contains(alias.logicalKey)) return true;
  final text = character.toLowerCase();
  return down.any((key) => key.keyLabel.toLowerCase() == text);
}

bool _hasEither(
  Set<LogicalKeyboardKey> down,
  LogicalKeyboardKey left,
  LogicalKeyboardKey right,
) => down.contains(left) || down.contains(right);

/// A character the package maps to a fixed hardware key and a built-in word.
class _KeyAlias {
  const new(this.spellings, this.logicalKey, this.word);

  /// The character texts that name this alias, compared in lower case.
  final List<String> spellings;

  /// The hardware key the alias stands for.
  final LogicalKeyboardKey logicalKey;

  /// Reads the alias's built-in word.
  final String Function(StratumLabels labels) word;
}

final _aliases = <_KeyAlias>[
  _KeyAlias(
    ['esc', 'escape'],
    LogicalKeyboardKey.escape,
    (l) => l.escapeKeyName,
  ),
  _KeyAlias(['space', ' '], LogicalKeyboardKey.space, (l) => l.spaceKeyName),
  _KeyAlias(['↑'], LogicalKeyboardKey.arrowUp, (l) => l.upArrowKeyName),
  _KeyAlias(['↓'], LogicalKeyboardKey.arrowDown, (l) => l.downArrowKeyName),
  _KeyAlias(['←'], LogicalKeyboardKey.arrowLeft, (l) => l.leftArrowKeyName),
  _KeyAlias(['→'], LogicalKeyboardKey.arrowRight, (l) => l.rightArrowKeyName),
  _KeyAlias(
    ['↵', 'return', 'enter'],
    LogicalKeyboardKey.enter,
    (l) => l.returnKeyName,
  ),
  _KeyAlias(
    ['⌫', 'backspace'],
    LogicalKeyboardKey.backspace,
    (l) => l.backspaceKeyName,
  ),
];

/// The alias [character] names, case ignored, else null.
_KeyAlias? _aliasOf(String character) {
  final text = character.toLowerCase();
  for (final alias in _aliases) {
    if (alias.spellings.contains(text)) return alias;
  }
  return null;
}
