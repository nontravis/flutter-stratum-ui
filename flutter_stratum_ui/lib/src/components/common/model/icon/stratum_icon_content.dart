import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_icon_content.freezed.dart';

/// What an icon tile shows: a glyph, an emoji, or an avatar's initials.
///
/// Read it with a Dart `switch`; each arm carries the one part its content
/// draws, so no call compiles that draws nothing.
@valueModel
sealed class StratumIconContent with _$StratumIconContent {
  /// A glyph drawn from [icon], the regular weight.
  ///
  /// [filled] is the fill weight of the same glyph; a tile style draws it, and
  /// null draws [icon] there too.
  const factory icon(IconData icon, {IconData? filled}) = StratumIconGlyph;

  /// A single [emoji].
  @Assert("emoji != ''", 'StratumIconContent.emoji must not be empty.')
  const factory emoji(String emoji) = StratumIconEmoji;

  /// The [initials] of a squared avatar tinted [color], such as a country
  /// code.
  @Assert(
    "initials != ''",
    'StratumIconContent.avatar initials must not be empty.',
  )
  const factory avatar({
    required String initials,
    @Default(StratumBadgeColor.blue) StratumBadgeColor color,
  }) = StratumIconAvatar;
}
