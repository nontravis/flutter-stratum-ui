import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_shortcut_choice_result.freezed.dart';

/// What came of an EndUser's new keys for a shortcut: kept, or refused with
/// the reason a settings screen shows.
@valueModel
sealed class StratumShortcutChoiceResult with _$StratumShortcutChoiceResult {
  /// The new keys are kept and bind in place of the old ones.
  const factory done() = StratumShortcutChoiceDone;

  /// Refused: the shortcut named [otherId] holds the keys in the same scope,
  /// a scope above, or a scope below; the old keys stay.
  const factory taken(String otherId) = StratumShortcutChoiceTaken;

  /// Refused: the browser keeps [key] from the page; the old keys stay.
  const factory reserved(StratumKey key) = StratumShortcutChoiceReserved;

  /// Refused: the keys hold no key, or more than one, besides the modifiers;
  /// the old keys stay.
  const factory invalid() = StratumShortcutChoiceInvalid;
}
