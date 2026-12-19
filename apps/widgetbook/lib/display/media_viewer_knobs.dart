import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'image_knobs.dart' show samplePicturePath;
import 'sample_load.dart';

/// One field per `MediaViewer` constructor param, the `argsType` of its
/// stories; the viewer is a route, so the Playground's knobs drive the
/// arguments of `showMediaViewer`, which takes the same ones.
///
/// `items` picks a set of [MediaSample]s the launcher draws as thumbnails and
/// hands the viewer as items; a start index past the set's end falls to its
/// last item before the call.
class MediaViewerKnobs {
  const MediaViewerKnobs({
    required this.items,
    this.initialIndex = 0,
    required this.actions,
    required this.semanticLabel,
    required this.zoomInLabel,
    required this.zoomOutLabel,
    required this.nextLabel,
    required this.previousLabel,
    required this.moreLabel,
    required this.videoBadgeLabel,
    required this.positionLabelBuilder,
  });

  final RequiredPreset<List<MediaSample>> items;
  final int initialIndex;
  final Preset<List<MediaViewerAction>> actions;
  final Preset<String> semanticLabel;
  final Preset<String> zoomInLabel;
  final Preset<String> zoomOutLabel;
  final Preset<String> nextLabel;
  final Preset<String> previousLabel;
  final Preset<String> moreLabel;
  final Preset<String> videoBadgeLabel;
  final Preset<String Function(int position, int count, MediaViewerItem item)>
  positionLabelBuilder;
}

/// One picture of the catalog's launcher: the thumbnail the page draws and
/// the viewer item it hands `showMediaViewer`.
class MediaSample {
  MediaSample({
    required this.id,
    required this.name,
    required this.picture,
    this.isVideo = false,
    this.previewHash,
    this.caption,
    this.title,
    this.subtitle,
    this.isLabelled = false,
    this.load = SampleLoad.instant,
  });

  /// Tells this sample from the others of its set; also its hero tag's key.
  final String id;

  /// The thumbnail's alt text, and the item's screen-reader name when
  /// [isLabelled].
  final SampleText name;

  final ImageProvider picture;

  /// Whether the item is a video, shown by its poster.
  final bool isVideo;

  /// The base64 ThumbHash of the picture, the item's preview and its
  /// thumbnail's.
  final String? previewHash;

  final SampleText? caption;

  /// The item's top-bar title and subtitle, such as a sender and a send time.
  final SampleText? title;
  final SampleText? subtitle;

  /// Whether the item carries its own screen-reader name; else it reads the
  /// built-in position label.
  final bool isLabelled;

  /// How the item's picture arrives in the viewer.
  final SampleLoad load;

  /// The picture the thumbnail draws: the failing one when the item fails, so
  /// the failed look shows there too.
  late final ImageProvider thumbnail = load == SampleLoad.fails
      ? LoadingPicture(picture, load)
      : picture;

  /// This sample without its title and subtitle.
  MediaSample untitled() => MediaSample(
    id: id,
    name: name,
    picture: picture,
    isVideo: isVideo,
    previewHash: previewHash,
    caption: caption,
    isLabelled: isLabelled,
    load: load,
  );

  /// The viewer item of this sample, carrying [heroTag]; a slow one gets a new
  /// load each time, so its preview shows on every open.
  MediaViewerItem toItem(BuildContext context, Object? heroTag) {
    final itemPicture = switch (load) {
      SampleLoad.slow => LoadingPicture(picture, load),
      SampleLoad.fails => thumbnail,
      SampleLoad.instant || SampleLoad.never => picture,
    };
    final preview = ThumbHashImage.tryParse(previewHash);
    final label = isLabelled ? name.of(context) : null;
    final text = caption?.of(context);
    final titleText = title?.of(context);
    final subtitleText = subtitle?.of(context);
    return isVideo
        ? MediaViewerItem.video(
            itemPicture,
            preview: preview,
            caption: text,
            title: titleText,
            subtitle: subtitleText,
            semanticLabel: label,
            heroTag: heroTag,
          )
        : MediaViewerItem.image(
            itemPicture,
            preview: preview,
            caption: text,
            title: titleText,
            subtitle: subtitleText,
            semanticLabel: label,
            heroTag: heroTag,
          );
  }
}

/// The 64 px checkerboard of the catalog's assets.
const _checkerPath = samplePicturePath;

/// The generated 480 by 360 px sunset gradient.
const _sunsetPath = 'assets/sample_sunset.png';

/// The generated 480 by 360 px ocean gradient.
const _oceanPath = 'assets/sample_ocean.png';

/// The ThumbHash of the sunset picture.
const _sunsetHash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

final _sunset = MediaSample(
  id: 'sunset',
  name: const SampleText(th: 'พระอาทิตย์ตกที่อ่าว', en: 'Sunset over the bay'),
  picture: const AssetImage(_sunsetPath),
  previewHash: _sunsetHash,
  caption: const SampleText(th: 'ท้องฟ้ายามเย็นที่อ่าว', en: 'The bay at dusk'),
  title: const SampleText(th: 'มาลี', en: 'Mali'),
  subtitle: const SampleText(th: 'วันนี้ 18:05', en: 'Today, 18:05'),
  isLabelled: true,
);

final _ocean = MediaSample(
  id: 'ocean',
  name: const SampleText(th: 'ทะเลยามเช้า', en: 'Ocean at dawn'),
  picture: const AssetImage(_oceanPath),
  caption: const SampleText(th: 'คลื่นเล็กยามเช้า', en: 'Small waves at dawn'),
  title: const SampleText(th: 'มาลี', en: 'Mali'),
  subtitle: const SampleText(th: 'วันนี้ 06:12', en: 'Today, 06:12'),
);

final _checker = MediaSample(
  id: 'checker',
  name: const SampleText(th: 'ลายตารางหมากรุก', en: 'Checkerboard'),
  picture: const AssetImage(_checkerPath),
);

final _clip = MediaSample(
  id: 'clip',
  name: const SampleText(th: 'คลิปล่องเรือ', en: 'Boat trip clip'),
  picture: const AssetImage(_oceanPath),
  isVideo: true,
  caption: const SampleText(th: 'ล่องเรือ 0:42', en: 'Boat trip, 0:42'),
  title: const SampleText(th: 'ชาติ', en: 'Chart'),
  subtitle: const SampleText(th: 'เมื่อวาน 20:30', en: 'Yesterday, 20:30'),
);

final _slowSunset = MediaSample(
  id: 'slow-sunset',
  name: const SampleText(th: 'ภาพที่โหลดช้า', en: 'A slow picture'),
  picture: const AssetImage(_sunsetPath),
  previewHash: _sunsetHash,
  caption: const SampleText(
    th: 'พรีวิวขึ้นก่อน แล้วภาพจริงค่อยตามมา',
    en: 'The preview shows first, then the picture',
  ),
  load: SampleLoad.slow,
);

final _broken = MediaSample(
  id: 'broken',
  name: const SampleText(th: 'ภาพที่โหลดไม่ได้', en: 'A picture that fails'),
  picture: const AssetImage(_sunsetPath),
  caption: const SampleText(th: 'โหลดภาพไม่สำเร็จ', en: 'The picture failed'),
  load: SampleLoad.fails,
);

/// The samples of the Variants story and of the examples.
final mediaImageSample = _sunset;
final mediaVideoSample = _clip;
final mediaSlowSample = _slowSunset;
final mediaFailedSample = _broken;

/// The pictures of a message or a gallery: two photos, a small one, and a
/// clip.
final mediaGallerySamples = <MediaSample>[_sunset, _ocean, _checker, _clip];

/// The gallery with no title or subtitle on any item.
final mediaUntitledSamples = <MediaSample>[
  for (final sample in mediaGallerySamples) sample.untitled(),
];

/// The gallery with a picture that fails to load in the middle.
final mediaFailingGallerySamples = <MediaSample>[_sunset, _broken, _clip];

/// The sets the Playground's `items` knob picks from.
final mediaSetPresets = <RequiredPreset<List<MediaSample>>>[
  RequiredPreset('Gallery', (context) => mediaGallerySamples),
  RequiredPreset('One image', (context) => [_sunset]),
  RequiredPreset('Gallery without titles', (context) => mediaUntitledSamples),
  RequiredPreset('Slow to load', (context) => [_slowSunset, _ocean]),
  RequiredPreset('With a failed item', (context) => mediaFailingGallerySamples),
];

const _shareLabel = SampleText(th: 'แชร์', en: 'Share');
const _deleteLabel = SampleText(th: 'ลบ', en: 'Delete');

/// `None`, then a share and a delete action, each reporting its press.
final mediaActionPresets = <Preset<List<MediaViewerAction>>>[
  const Preset.none(),
  Preset('Share and delete', mediaActions),
];

/// A share and a delete action whose press shows `'<name> called'` in the
/// page's report.
List<MediaViewerAction> mediaActions(BuildContext context) {
  final share = reportCallback(context, 'Share');
  final delete = reportCallback(context, 'Delete');
  return [
    MediaViewerAction(
      icon: PhosphorIconsRegular.shareNetwork,
      label: _shareLabel.of(context),
      onPressed: (item) => share(),
    ),
    MediaViewerAction(
      icon: PhosphorIconsRegular.trash,
      label: _deleteLabel.of(context),
      onPressed: (item) => delete(),
    ),
  ];
}

/// `None`, which reads the built-in text, then a text of the app's own.
List<Preset<String>> _labelPresets(SampleText text) => [
  const Preset.none(),
  Preset('Sample text', text.of),
];

final mediaSemanticLabelPresets = _labelPresets(
  const SampleText(th: 'รูปภาพจากทริป', en: 'Trip photos'),
);

final mediaZoomInLabelPresets = _labelPresets(
  const SampleText(th: 'ขยายรูป', en: 'Enlarge'),
);

final mediaZoomOutLabelPresets = _labelPresets(
  const SampleText(th: 'ย่อรูป', en: 'Shrink'),
);

final mediaNextLabelPresets = _labelPresets(
  const SampleText(th: 'รูปถัดไป', en: 'Next photo'),
);

final mediaPreviousLabelPresets = _labelPresets(
  const SampleText(th: 'รูปก่อนหน้า', en: 'Previous photo'),
);

final mediaMoreLabelPresets = _labelPresets(
  const SampleText(th: 'ตัวเลือกอื่น', en: 'More options'),
);

final mediaVideoBadgeLabelPresets = _labelPresets(
  const SampleText(th: 'คลิปวิดีโอ', en: 'Clip'),
);

const _photoWord = SampleText(th: 'รูปที่', en: 'Photo');

/// `None`, which reads the built-in position text, then a builder of the
/// app's own that words the one-based position and the count.
final mediaPositionLabelPresets =
    <Preset<String Function(int position, int count, MediaViewerItem item)>>[
      const Preset.none(),
      Preset('Photo 3/10', (context) {
        final word = _photoWord.of(context);
        return (position, count, item) => '$word $position/$count';
      }),
    ];
