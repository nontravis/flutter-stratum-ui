import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/schema_version.freezed.dart';

/// The `$schema` version of a `theme.yaml` file:
/// `stratum-theme/v<major>.<minor>.<patch>`.
@immutable
@valueModel
class StratumSchemaVersion with _$StratumSchemaVersion {
  const new(this.major, this.minor, this.patch);

  /// The newest version this package reads: `stratum-theme/v2.11.0`, the
  /// version that adds the `media-plate` opacity of each `opacity` set to
  /// `v2.10`, which adds the `animation.spring.pageSnap` spring to `v2.9`,
  /// which moves the `opacity` group into `light`, `dark`,
  /// `highContrastLight`, and `highContrastDark` sets, as in `color`, from
  /// the flat `disabled` and `scrim` of `v2.8`, which adds the
  /// `{ light, dark }` pair of an `assets.<slot>` to `v2.7`, which adds the
  /// chat curves `animation.curve.chat`, `emphasizedOut`, `overshoot`, and
  /// `change` and the swipe springs of `animation.spring` to `v2.6`, which
  /// adds the optional `inset` key of a `shadow` layer, the
  /// `shadow.hover`, `shadow.hover-light`, and `shadow.hover-destructive`
  /// levels, and `component.disabled-grayscale` to `v2.5`, which keeps only
  /// `component.default-size` and the four timing values in the `component`
  /// group of `v2.4`, which adds
  /// `animation.duration.macro` and
  /// `animation.duration.transition` to `v2.3`, which adds the
  /// `shadow.text` level to `v2.2`, which adds the
  /// `illustrations` group to `v2.1`, which adds `animation.presence` and
  /// `animation.swap` to `v2.0`, which spells the fifth window size
  /// `big-desktop`; every `v1` file is unsupported.
  static const current = StratumSchemaVersion(2, 11, 0);

  static final _pattern = RegExp(r'^stratum-theme/v(\d+)\.(\d+)\.(\d+)$');

  /// Reads `stratum-theme/v<major>.<minor>.<patch>`; null when [value] does
  /// not match.
  static StratumSchemaVersion? tryParse(String value) {
    final match = _pattern.firstMatch(value);
    if (match == null) return null;
    final major = int.tryParse(match[1]!);
    final minor = int.tryParse(match[2]!);
    final patch = int.tryParse(match[3]!);
    if (major == null || minor == null || patch == null) return null;
    return StratumSchemaVersion(major, minor, patch);
  }

  final int major;
  final int minor;
  final int patch;

  /// The same major as [current] and a minor no newer than its; any patch.
  bool get isSupported => major == current.major && minor <= current.minor;

  @override
  String toString() => 'stratum-theme/v$major.$minor.$patch';
}
