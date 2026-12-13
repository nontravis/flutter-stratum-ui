import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/image_knobs.dart' show samplePicturePath;
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumRichTooltip` constructor param that takes a knob, the
/// `argsType` of its stories.
///
/// The two press callbacks have no field: the stories wire each to report its
/// name on screen.
class RichTooltipKnobs {
  const RichTooltipKnobs({
    required this.title,
    required this.description,
    required this.image,
    required this.shortcutKeys,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
    this.tailSide,
    this.tailOffset = 0.5,
    required this.customWidth,
    this.themeMode,
  });

  final Preset<String> title;
  final Preset<String> description;
  final Preset<StratumImage> image;
  final Preset<List<StratumKey>> shortcutKeys;
  final Preset<String> primaryActionLabel;
  final Preset<String> secondaryActionLabel;
  final StratumOverlaySide? tailSide;
  final double tailOffset;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
}

/// The texts the bubble's presets and scenes share, in Thai and English.
abstract final class RichTooltipTexts {
  static const title = SampleText(th: 'แชร์มุมมอง', en: 'Share a view');
  static const description = SampleText(
    th: 'ส่งลิงก์แบบอ่านอย่างเดียว',
    en: 'Send a read-only link.',
  );
  static const primaryAction = SampleText(th: 'คัดลอกลิงก์', en: 'Copy link');
  static const secondaryAction = SampleText(th: 'ไว้ทีหลัง', en: 'Maybe later');
  static const imageLabel = SampleText(th: 'ภาพตัวอย่าง', en: 'Preview');
}

/// The sample picture of the bubble, at the 16 : 10 ratio the Figma image
/// draws.
StratumImage sampleRichTooltipImage(BuildContext context) => StratumImage(
  image: const AssetImage(samplePicturePath),
  semanticLabel: RichTooltipTexts.imageLabel.of(context),
  ratio: StratumMediaRatio.r16x10,
);

/// The title of the bubble: a short phrase, then `None`, which shows no
/// title.
final richTooltipTitlePresets = <Preset<String>>[
  Preset('Short phrase', (context) => RichTooltipTexts.title.of(context)),
  const Preset.none(),
];

/// The body of the bubble: one sentence, then `None`, which shows no body.
final richTooltipDescriptionPresets = <Preset<String>>[
  Preset('One sentence', (context) => RichTooltipTexts.description.of(context)),
  const Preset.none(),
];

/// The picture of the bubble: `None`, then a sample picture.
final richTooltipImagePresets = <Preset<StratumImage>>[
  const Preset.none(),
  Preset('Sample picture', sampleRichTooltipImage),
];

/// The shortcut of the bubble: `None`, one modifier and a letter, then three
/// keys.
final richTooltipShortcutKeysPresets = <Preset<List<StratumKey>>>[
  const Preset.none(),
  Preset(
    'Command K',
    (_) => const [StratumKey.command(), StratumKey.character('K')],
  ),
  Preset(
    'Command Shift P',
    (_) => const [
      StratumKey.command(),
      StratumKey.shift(),
      StratumKey.character('P'),
    ],
  ),
];

/// The first action: a verb label, then `None`, which shows no action.
final richTooltipPrimaryActionPresets = <Preset<String>>[
  Preset('Verb label', (context) => RichTooltipTexts.primaryAction.of(context)),
  const Preset.none(),
];

/// The second action: a label, then `None`, which shows no action.
final richTooltipSecondaryActionPresets = <Preset<String>>[
  Preset(
    'Verb label',
    (context) => RichTooltipTexts.secondaryAction.of(context),
  ),
  const Preset.none(),
];

/// The `customWidth` presets: `None`, which takes the Figma width, then 260
/// and 340 px.
final richTooltipCustomWidthPresets = customSizePresets(const [260.0, 340.0]);
