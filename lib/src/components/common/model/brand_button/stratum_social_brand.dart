import 'dart:ui' show Color;

import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_social_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_social_brand.freezed.dart';

/// One social identity provider: its name, its mark for each style, and the
/// colors of its filled button.
///
/// The record holds no label text: a button reads its built-in label and
/// fills it with [name].
@valueModel
abstract class StratumSocialBrand with _$StratumSocialBrand {
  /// Creates a provider called [name], a proper noun shown untranslated.
  ///
  /// [filledBackground] and [filledForeground] are the filled style's colors.
  @Assert('name != ""', 'StratumSocialBrand.name must not be empty')
  const factory({
    /// The provider's name, shown untranslated.
    required String name,

    /// The mark layers of the filled style; pass a list you never mutate.
    required List<StratumBrandMarkLayer> filledMark,

    /// The mark layers of the outline style; pass a list you never mutate.
    required List<StratumBrandMarkLayer> outlineMark,

    /// The mark layers of the shaded style; pass a list you never mutate.
    required List<StratumBrandMarkLayer> shadedMark,

    /// The fill of the filled style; null takes the theme's filled button
    /// fill.
    Color? filledBackground,

    /// The label color of the filled style; null takes the theme's filled
    /// button label color.
    Color? filledForeground,

    /// The theme tier the filled style lays over its fill while hovered or
    /// pressed; a record that leaves both filled colors null ignores it.
    @Default(StratumBrandHoverTone.plain) StratumBrandHoverTone filledHoverTone,
  }) = _StratumSocialBrand;

  const new _();

  /// Google.
  static const google = StratumSocialBrand(
    name: 'Google',
    filledHoverTone: StratumBrandHoverTone.reverse,
    filledMark: _google,
    outlineMark: _google,
    shadedMark: _google,
    filledBackground: Color(0xFF131314),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// X, the former Twitter.
  static const x = StratumSocialBrand(
    name: 'X',
    filledHoverTone: StratumBrandHoverTone.reverse,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumSocialMarks.twitterFilled,
        followsForeground: false,
      ),
    ],
    outlineMark: _x,
    shadedMark: _x,
    filledBackground: Color(0xFF000000),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// Facebook.
  static const facebook = StratumSocialBrand(
    name: 'Facebook',
    filledHoverTone: StratumBrandHoverTone.plain,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumSocialMarks.facebookFilled,
        followsForeground: false,
      ),
    ],
    outlineMark: _facebook,
    shadedMark: _facebook,
    filledBackground: Color(0xFF1877F2),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// Apple.
  static const apple = StratumSocialBrand(
    name: 'Apple',
    filledHoverTone: StratumBrandHoverTone.reverse,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumSocialMarks.appleFilledPrimary,
        followsForeground: true,
      ),
    ],
    outlineMark: _apple,
    shadedMark: _apple,
  );

  /// GitHub.
  static const gitHub = StratumSocialBrand(
    name: 'GitHub',
    filledHoverTone: StratumBrandHoverTone.reverse,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumSocialMarks.githubFilledPrimary,
        followsForeground: true,
      ),
    ],
    outlineMark: _gitHub,
    shadedMark: _gitHub,
  );

  /// Microsoft.
  static const microsoft = StratumSocialBrand(
    name: 'Microsoft',
    filledHoverTone: StratumBrandHoverTone.plain,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumSocialMarks.microsoftFilled,
        followsForeground: false,
      ),
    ],
    outlineMark: _microsoft,
    shadedMark: _microsoft,
    filledBackground: Color(0xFF0067B8),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// LINE.
  static const line = StratumSocialBrand(
    name: 'LINE',
    filledHoverTone: StratumBrandHoverTone.light,
    filledMark: _line,
    outlineMark: _line,
    shadedMark: _line,
    filledBackground: Color(0xFF00C300),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// The layers of the mark [style] draws.
  List<StratumBrandMarkLayer> markOf(StratumBrandButtonStyle style) {
    return switch (style) {
      StratumBrandButtonStyle.filled => filledMark,
      StratumBrandButtonStyle.outline => outlineMark,
      StratumBrandButtonStyle.shaded => shadedMark,
    };
  }
}

const _google = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.google,
    followsForeground: false,
  ),
];

const _x = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.twitterPrimary,
    followsForeground: true,
  ),
];

const _facebook = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.facebook,
    followsForeground: false,
  ),
];

const _apple = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.applePrimary,
    followsForeground: true,
  ),
];

const _gitHub = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.githubPrimary,
    followsForeground: true,
  ),
];

const _microsoft = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.microsoft,
    followsForeground: false,
  ),
];

const _line = [
  StratumBrandMarkLayer(
    artwork: StratumSocialMarks.line,
    followsForeground: false,
  ),
];
