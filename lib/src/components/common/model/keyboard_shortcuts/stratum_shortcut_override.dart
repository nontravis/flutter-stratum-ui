import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_shortcut_override.freezed.dart';

/// The app's replacement for the keys of every shortcut that shares one id.
///
/// Each key list holds exactly one key other than the modifiers, as a
/// shortcut's own keys do, and passes the same checks in its scope. Those
/// asserts keep `keys` and `platforms` from being const, so a map of
/// overrides is never const.
@valueModel
sealed class StratumShortcutOverride with _$StratumShortcutOverride {
  /// Binds [keys] in place of the declared keys on every platform.
  @Assert('keys.isNotEmpty', 'keys must not be empty')
  @Assert(
    'keys.where((key) => !key.isModifier).length == 1',
    'keys must hold exactly one key other than the modifiers',
  )
  factory keys(List<StratumKey> keys) = StratumShortcutOverrideKeys;

  /// Binds each platform's keys in place of the declared keys there; a
  /// platform [keys] leaves out keeps the declared keys.
  @Assert(
    'keys.values.every((keys) => keys.isNotEmpty)',
    'keys must not be empty',
  )
  @Assert(
    'keys.values.every((keys) => '
        'keys.where((key) => !key.isModifier).length == 1)',
    'keys must hold exactly one key other than the modifiers',
  )
  factory platforms(Map<TargetPlatform, List<StratumKey>> keys) =
      StratumShortcutOverridePlatforms;

  /// Binds no keys and shows no caps.
  const factory off() = StratumShortcutOverrideOff;

  const new _();

  /// The keys that bind on [platform] in place of [declared]; null when off.
  @internal
  List<StratumKey>? keysFor(
    TargetPlatform platform,
    List<StratumKey> declared,
  ) => switch (this) {
    StratumShortcutOverrideKeys(:final keys) => keys,
    StratumShortcutOverridePlatforms(:final keys) => keys[platform] ?? declared,
    StratumShortcutOverrideOff() => null,
  };
}
