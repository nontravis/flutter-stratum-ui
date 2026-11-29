import 'package:flutter/services.dart';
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
        _CharacterKey(:final character) => character,
      };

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
        _CommandKey() => spokenName(labels).toLowerCase(),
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
    _CharacterKey(:final character, :final logicalKey) => _characterIsDownIn(
      down,
      character,
      logicalKey,
    ),
  };
}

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
