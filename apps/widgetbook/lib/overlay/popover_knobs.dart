import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/avatar_group_knobs.dart' show avatarGroupPeople;
import '../display/image_knobs.dart' show samplePicturePath;
import '../kit/callback_report.dart' show reportCallback;
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumPopover` constructor param that takes a knob, the
/// `argsType` of its stories.
///
/// The four press callbacks have no field: the stories wire each to report
/// its name on screen.
class PopoverKnobs {
  const PopoverKnobs({
    required this.title,
    required this.description,
    required this.image,
    required this.link,
    this.content = SlotPreset.none,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.negativeLabel,
    this.primaryClosesPopover = true,
    this.secondaryClosesPopover = true,
    this.tertiaryClosesPopover = true,
    this.negativeClosesPopover = true,
    this.reverse = false,
    this.tailSide,
    this.tailOffset = 0.5,
    this.type = StratumPopoverType.full,
    required this.customWidth,
    this.themeMode,
  });

  final Preset<String> title;
  final Preset<String> description;
  final Preset<Widget> image;
  final Preset<Widget> link;
  final SlotPreset content;
  final Preset<String> primaryLabel;
  final Preset<String> secondaryLabel;
  final Preset<String> tertiaryLabel;
  final Preset<String> negativeLabel;
  final bool primaryClosesPopover;
  final bool secondaryClosesPopover;
  final bool tertiaryClosesPopover;
  final bool negativeClosesPopover;
  final bool reverse;
  final StratumOverlaySide? tailSide;
  final double tailOffset;
  final StratumPopoverType type;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
}

/// The texts the popover's presets and scenes share, in Thai and English.
abstract final class PopoverTexts {
  static const title = SampleText(th: 'ตัวกรอง', en: 'Filters');
  static const description = SampleText(
    th: 'เลือกตัวกรองเพื่อจำกัดรายการให้เหลือเฉพาะที่ต้องการ',
    en: 'Narrow the list to what you need.',
  );
  static const link = SampleText(th: 'ดูเพิ่มเติม', en: 'Learn more');
  static const primary = SampleText(th: 'ใช้ตัวกรอง', en: 'Apply');
  static const secondary = SampleText(th: 'ล้างค่า', en: 'Reset');
  static const tertiary = SampleText(th: 'ยกเลิก', en: 'Cancel');
  static const negative = SampleText(th: 'ลบ', en: 'Delete');
  static const imageLabel = SampleText(th: 'ภาพตัวอย่าง', en: 'Preview');
}

/// The sample picture of the popover, at the 16 : 10 ratio the Figma image
/// draws.
StratumImage samplePopoverImage(BuildContext context) => StratumImage(
  image: const AssetImage(samplePicturePath),
  semanticLabel: PopoverTexts.imageLabel.of(context),
  ratio: StratumMediaRatio.r16x10,
);

/// The sample picture as a preview that opens the viewer on a press, at the
/// ratio of [samplePopoverImage].
StratumMediaPreview samplePopoverPreview(BuildContext context) =>
    StratumMediaPreview(
      item: const MediaViewerItem.image(
        AssetImage(samplePicturePath),
        tag: 'popover-picture',
      ),
      semanticLabel: PopoverTexts.imageLabel.of(context),
      ratio: StratumMediaRatio.r16x10,
    );

/// A row of five sample people, the avatar group the popover's image spot
/// takes in place of a picture.
Widget samplePopoverAvatarGroup(BuildContext context) =>
    StratumAvatarGroup(members: avatarGroupPeople(context, 5));

/// The link under the text: its words in [text], running [onPressed] on a
/// tap.
Widget samplePopoverLink(
  BuildContext context,
  SampleText text,
  VoidCallback onPressed,
) => StratumLinkText(text: text.of(context), onPressed: onPressed);

/// The title: a short phrase, then `None`, which shows no title.
final popoverTitlePresets = <Preset<String>>[
  Preset('Short phrase', (context) => PopoverTexts.title.of(context)),
  const Preset.none(),
];

/// The body: one sentence, then `None`, which shows no description.
final popoverDescriptionPresets = <Preset<String>>[
  Preset('One sentence', (context) => PopoverTexts.description.of(context)),
  const Preset.none(),
];

/// The image spot: `None`, then a sample picture, a preview that opens the
/// viewer, and an avatar group.
final popoverImagePresets = <Preset<Widget>>[
  const Preset.none(),
  Preset('Sample picture', samplePopoverImage),
  Preset('Preview that opens', samplePopoverPreview),
  Preset('Avatar group', samplePopoverAvatarGroup),
];

/// The link: `None`, then a link that reports its tap.
final popoverLinkPresets = <Preset<Widget>>[
  const Preset.none(),
  Preset(
    'Link text',
    (context) => samplePopoverLink(
      context,
      PopoverTexts.link,
      reportCallback(context, 'link onPressed'),
    ),
  ),
];

/// The primary button: a verb label, then `None`, which shows no button.
final popoverPrimaryPresets = <Preset<String>>[
  Preset('Verb label', (context) => PopoverTexts.primary.of(context)),
  const Preset.none(),
];

/// The secondary button: a label, then `None`, which shows no button.
final popoverSecondaryPresets = <Preset<String>>[
  Preset('Verb label', (context) => PopoverTexts.secondary.of(context)),
  const Preset.none(),
];

/// The tertiary button: a label, then `None`, which shows no button.
final popoverTertiaryPresets = <Preset<String>>[
  Preset('Verb label', (context) => PopoverTexts.tertiary.of(context)),
  const Preset.none(),
];

/// The destructive button: `None`, then a verb label.
final popoverNegativePresets = <Preset<String>>[
  const Preset.none(),
  Preset('Verb label', (context) => PopoverTexts.negative.of(context)),
];

/// The `customWidth` presets: `None`, which takes the Figma width, then 280
/// and 400 px.
final popoverCustomWidthPresets = customSizePresets(const [280.0, 400.0]);
