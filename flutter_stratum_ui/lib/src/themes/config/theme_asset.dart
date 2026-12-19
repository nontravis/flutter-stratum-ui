import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/theme_asset.freezed.dart';

/// How the file of an asset slot renders, read from its extension.
enum StratumAssetKind {
  /// `png`, `jpg`, `jpeg`, `webp`, or `gif`.
  image,

  /// `svg`.
  svg,

  /// `json` or `lottie`: a Lottie animation.
  lottie;

  /// The kind for a file [extension] in any case; null for any other
  /// extension.
  static StratumAssetKind? fromExtension(String extension) =>
      switch (extension.toLowerCase()) {
        'png' || 'jpg' || 'jpeg' || 'webp' || 'gif' => image,
        'svg' => svg,
        'json' || 'lottie' => lottie,
        _ => null,
      };
}

/// One asset slot of a theme (`splash-screen`, `loading`, `logo`).
@immutable
@valueModel
class StratumThemeAsset with _$StratumThemeAsset {
  const new({required this.kind, required this.path});

  /// How the file renders.
  final StratumAssetKind kind;

  /// The folder of the file that set the slot, a single `/`, then the
  /// slot's relative path.
  final String path;

  @override
  String toString() => 'StratumThemeAsset(kind: ${kind.name}, path: $path)';
}

/// What an asset slot names: one file for every theme mode, or a light and a
/// dark file.
@valueModel
sealed class StratumThemeAssetSlot with _$StratumThemeAssetSlot {
  const new _();

  /// One [asset] that every theme mode draws.
  const factory single(StratumThemeAsset asset) = StratumSingleThemeAssetSlot;

  /// A [light] file for the light theme modes and a [dark] file for the dark
  /// ones.
  const factory pair({
    required StratumThemeAsset light,
    required StratumThemeAsset dark,
  }) = StratumPairThemeAssetSlot;

  /// The file the dark or the light theme modes draw.
  StratumThemeAsset forMode({required bool dark}) => switch (this) {
    StratumSingleThemeAssetSlot(:final asset) => asset,
    StratumPairThemeAssetSlot(light: final lightAsset, dark: final darkAsset) =>
      dark ? darkAsset : lightAsset,
  };

  /// Every file of the slot: one for a single, the light then the dark for a
  /// pair.
  List<StratumThemeAsset> get files => switch (this) {
    StratumSingleThemeAssetSlot(:final asset) => [asset],
    StratumPairThemeAssetSlot(:final light, :final dark) => [light, dark],
  };
}
