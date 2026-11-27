import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/illustration_file.freezed.dart';

/// The svg file a theme names for one illustration: one file for every color
/// set, or a light and a dark file. Each path is an asset key, the folder of
/// the file that set it, a single `/`, then the relative path.
@valueModel
sealed class StratumIllustrationFile with _$StratumIllustrationFile {
  /// One [path] that every color set draws.
  const factory single(String path) = StratumSingleIllustrationFile;

  /// A [light] path for the light color sets and a [dark] path for the dark
  /// ones.
  const factory pair({required String light, required String dark}) =
      StratumPairIllustrationFile;
}
