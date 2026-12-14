import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_attachment/stratum_media_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumMediaAttachment` constructor param but the two
/// callbacks, the `argsType` of its stories, then the helper knobs `pressable`
/// and `expandable`.
///
/// The callbacks have no field: the story passes callbacks that report
/// `onMediaPressed called` and `onOverflowPressed called`. `pressable` decides
/// whether `onMediaPressed` is set, which turns each picture into a button,
/// and `expandable` whether `onOverflowPressed` is set, which does the same
/// for the badge.
class MediaAttachmentKnobs {
  const MediaAttachmentKnobs({
    required this.media,
    this.visible = 3,
    required this.moreImagesLabel,
    required this.customStyle,
    this.pressable = true,
    this.expandable = true,
  });

  final RequiredPreset<List<StratumChatAttachmentMedia>> media;
  final int visible;
  final Preset<String Function(int hidden)> moreImagesLabel;
  final Preset<StratumMediaAttachmentCustomStyle> customStyle;
  final bool pressable;
  final bool expandable;
}

const _ocean = SampleText(th: 'ทะเลยามเช้า', en: 'Ocean at dawn');
const _sunset = SampleText(th: 'พระอาทิตย์ตก', en: 'Sunset over the hills');
const _square = SampleText(th: 'รูปสี่เหลี่ยมจัตุรัส', en: 'Square sample');
const _harbor = SampleText(th: 'ท่าเรือยามเช้า', en: 'Harbor at dawn');
const _cliffs = SampleText(th: 'หน้าผาริมทะเล', en: 'Cliffs by the sea');

const _oceanImage = AssetImage('assets/sample_ocean.png');
const _sunsetImage = AssetImage('assets/sample_sunset.png');
const _squareImage = AssetImage('assets/sample_image.png');

/// The pictures a sample message attaches, five of them: 4:3 landscapes and
/// one square.
List<StratumChatAttachmentMedia> sampleAttachmentMedia(BuildContext context) =>
    [
      for (final (id, image, ratio, caption) in [
        ('ocean', _oceanImage, 4 / 3, _ocean),
        ('sunset', _sunsetImage, 4 / 3, _sunset),
        ('square', _squareImage, 1.0, _square),
        ('harbor', _oceanImage, 4 / 3, _harbor),
        ('cliffs', _sunsetImage, 4 / 3, _cliffs),
      ])
        StratumChatAttachmentMedia(
          id: id,
          image: image,
          aspectRatio: ratio,
          caption: caption.of(context),
        ),
    ];

/// The first [count] pictures of [sampleAttachmentMedia].
List<StratumChatAttachmentMedia> sampleMedia(BuildContext context, int count) =>
    sampleAttachmentMedia(context).take(count).toList();

/// The ratio of the tall sample picture: a portrait that crops to the tallest
/// single picture.
const double tallSampleRatio = 0.5;

/// The ratio of the wide sample picture: a panorama that keeps the shortest
/// single picture.
const double wideSampleRatio = 3;

/// One sample picture of the given [ratio], captioned [caption].
List<StratumChatAttachmentMedia> sampleShapedMedia(
  BuildContext context,
  double ratio,
  SampleText caption,
) => [
  StratumChatAttachmentMedia(
    id: 'shaped',
    image: _oceanImage,
    aspectRatio: ratio,
    caption: caption.of(context),
  ),
];

const _tall = SampleText(th: 'รูปแนวตั้งสูง', en: 'Tall picture');
const _wide = SampleText(th: 'รูปแนวนอนกว้าง', en: 'Wide picture');

/// One tall picture, which crops to the tallest height a single picture has.
List<StratumChatAttachmentMedia> sampleTallMedia(BuildContext context) =>
    sampleShapedMedia(context, tallSampleRatio, _tall);

/// One wide picture, which keeps the shortest height a single picture has.
List<StratumChatAttachmentMedia> sampleWideMedia(BuildContext context) =>
    sampleShapedMedia(context, wideSampleRatio, _wide);

/// One picture, a tall one and a wide one, two to four pictures, which fill
/// the row, and five, which add the "+2" badge. The last is the default.
final mediaAttachmentMediaPresets =
    <RequiredPreset<List<StratumChatAttachmentMedia>>>[
      RequiredPreset('One picture', (context) => sampleMedia(context, 1)),
      const RequiredPreset('One tall picture', sampleTallMedia),
      const RequiredPreset('One wide picture', sampleWideMedia),
      RequiredPreset('Two pictures', (context) => sampleMedia(context, 2)),
      RequiredPreset('Three pictures', (context) => sampleMedia(context, 3)),
      RequiredPreset('Four pictures', (context) => sampleMedia(context, 4)),
      RequiredPreset('Five pictures', (context) => sampleMedia(context, 5)),
    ];

const _showLabel = SampleText(
  th: 'ดูรูปภาพที่ซ่อน:',
  en: 'Show hidden pictures:',
);

/// `None`, which reads "N more images", then one that reads "Show hidden
/// pictures:" and the number.
final mediaAttachmentMoreImagesLabelPresets =
    <Preset<String Function(int hidden)>>[
      const Preset.none(),
      Preset(
        'Show hidden pictures',
        (context) =>
            (hidden) => '${_showLabel.of(context)} $hidden',
      ),
    ];

/// `None`, which draws the theme's looks, then two own looks: square pictures
/// and a brand badge.
final mediaAttachmentCustomStylePresets =
    <Preset<StratumMediaAttachmentCustomStyle>>[
      const Preset.none(),
      const Preset('Square pictures', _squarePictures),
      Preset(
        'Brand badge',
        (context) => StratumMediaAttachmentCustomStyle(
          badge: StratumChipStyle(
            labelColor: context.theme.color.text.color.brand,
          ),
        ),
      ),
    ];

StratumMediaAttachmentCustomStyle _squarePictures(BuildContext context) =>
    const StratumMediaAttachmentCustomStyle(
      picture: StratumMediaStyle(borderRadius: BorderRadius.zero),
    );
