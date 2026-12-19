import 'dart:ui' show Locale;

import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_artwork.freezed.dart';

/// One flag or bank logo: its names, its code, and its compiled vector data.
///
/// The flag and bank set classes hold one canonical `const` of this per name.
@valueModel
class StratumArtwork with _$StratumArtwork {
  const new({
    required this.name,
    required this.thaiName,
    required this.englishName,
    required this.data,
    this.code,
  });

  /// The kebab-case file name the Figma export gave it, such as
  /// `united-kingdom`.
  final String name;

  /// The country code or Bank of Thailand bank code, or null when it has none.
  final String? code;

  /// The display name under a Thai locale.
  final String thaiName;

  /// The display name under any other locale.
  final String englishName;

  /// The `vector_graphics` binary of the artwork, base64 encoded.
  final String data;

  /// Returns the Thai name under a Thai [locale], else the English name.
  ///
  /// Reads only `locale.languageCode`, in any letter case, so a script or
  /// country subtag changes nothing.
  String displayName(Locale locale) =>
      locale.languageCode.toLowerCase() == 'th' ? thaiName : englishName;

  /// `StratumArtwork(name)`, never the data.
  @override
  String toString() => 'StratumArtwork($name)';
}
