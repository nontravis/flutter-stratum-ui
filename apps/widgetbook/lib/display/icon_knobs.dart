import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import 'avatar_knobs.dart' show avatarFailingPicture;
import 'image_knobs.dart' show samplePicturePath;

/// The part of `StratumIconContent` the Playground draws.
enum IconContentKind { glyph, emoji, squareAvatar, circleAvatar }

/// One field per `StratumIcon` constructor param, then the helper knobs, the
/// `argsType` of its stories.
///
/// `content` picks the kind of the content; the helper knobs `glyph`,
/// `filledGlyph`, `emoji`, `initials`, `image`, and `avatarColor` fill the part
/// that kind draws, and `decorative` builds `StratumIcon.decorative`.
class IconKnobs {
  const IconKnobs({
    this.content = IconContentKind.glyph,
    required this.label,
    this.style = StratumIconStyle.ghost,
    this.size,
    required this.customSize,
    required this.customStyle,
    required this.metrics,
    required this.glyph,
    required this.filledGlyph,
    required this.emoji,
    required this.initials,
    required this.image,
    this.avatarColor = StratumBadgeColor.blue,
    this.decorative = false,
  });

  final IconContentKind content;
  final RequiredPreset<String> label;
  final StratumIconStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final Preset<StratumIconCustomStyle> customStyle;
  final Preset<StratumIconMetrics> metrics;
  final RequiredPreset<IconData> glyph;
  final Preset<IconData> filledGlyph;
  final RequiredPreset<String> emoji;
  final RequiredPreset<String> initials;
  final Preset<ImageProvider> image;
  final StratumBadgeColor avatarColor;
  final bool decorative;
}

/// The `glyph` presets of the icon page: three glyphs in the regular weight.
final iconGlyphPresets = <RequiredPreset<IconData>>[
  RequiredPreset('Bell', (context) => PhosphorIconsRegular.bell),
  RequiredPreset('Gear', (context) => PhosphorIconsRegular.gear),
  RequiredPreset('Star', (context) => PhosphorIconsRegular.star),
];

/// `None`, which draws the regular glyph in a tile too, then the fill weight
/// of each glyph preset.
final iconFilledGlyphPresets = <Preset<IconData>>[
  const Preset.none(),
  Preset('Bell fill', (context) => PhosphorIconsFill.bell),
  Preset('Gear fill', (context) => PhosphorIconsFill.gear),
  Preset('Star fill', (context) => PhosphorIconsFill.star),
];

/// The `emoji` presets of the icon page: one emoji each.
final iconEmojiPresets = <RequiredPreset<String>>[
  RequiredPreset('Party', (context) => '🎉'),
  RequiredPreset('Heart', (context) => '❤️'),
  RequiredPreset('Rocket', (context) => '🚀'),
];

/// The `initials` presets of the icon page: a country code and a short code.
final iconInitialsPresets = <RequiredPreset<String>>[
  RequiredPreset('Country code', (context) => 'TH'),
  RequiredPreset('Two letters', (context) => 'AB'),
];

/// `None`, which draws the initials, then the sample picture, and a picture
/// that fails to load, whose avatar falls back to the initials.
final iconImagePresets = <Preset<ImageProvider>>[
  const Preset.none(),
  Preset('Picture', (context) => const AssetImage(samplePicturePath)),
  Preset('Fails', (context) => avatarFailingPicture),
];

/// The `customSize` presets of the icon: `None`, then 18, 28, 40, 72 px.
///
/// Three sit between steps and one above the largest.
final iconCustomSizePresets = customSizePresets(const [18.0, 28.0, 40.0, 72.0]);

/// `None`, which leaves the icon on the theme's look, then a warm tile and a
/// square tile with a dark glyph.
final iconStylePresets = <Preset<StratumIconCustomStyle>>[
  const Preset.none(),
  Preset(
    'Amber tile',
    (context) => const StratumIconCustomStyle(
      background: Color(0xFFFFF3D6),
      foreground: Color(0xFF8A5A00),
      borderColor: Color(0xFFF2D58F),
    ),
  ),
  Preset(
    'Square',
    (context) => const StratumIconCustomStyle(radius: BorderRadius.zero),
  ),
];

/// `None`, which leaves the icon on the Figma step of its size, then the small
/// step's lengths, and the medium step with a wider padding.
final iconMetricsPresets = <Preset<StratumIconMetrics>>[
  const Preset.none(),
  Preset('Small step', (context) => StratumIconMetrics.of(WidgetSize.small)),
  Preset(
    'Wide padding',
    (context) => StratumIconMetrics.of(WidgetSize.medium).copyWith(padding: 8),
  ),
];
