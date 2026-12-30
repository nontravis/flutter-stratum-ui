import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart'
    show MediaFilePlaybackFactory;
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart'
    show MediaViewerActions, MediaViewerPdfPreviewer;
import 'package:material_ui/material_ui.dart' hide Badge;

import '../control/media_player_presets.dart';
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
    required this.previewers,
    required this.playbackFactory,
    this.startFirstClip = false,
    required this.playerLabels,
    required this.semanticLabel,
    required this.zoomInLabel,
    required this.zoomOutLabel,
    required this.nextLabel,
    required this.previousLabel,
    required this.moreLabel,
    required this.videoBadgeLabel,
    required this.positionLabelBuilder,
    required this.savedLabel,
    required this.copiedLabel,
    required this.noAppLabel,
    required this.actionFailedLabelBuilder,
    required this.actionUnsupportedLabelBuilder,
    required this.emptyFileLabel,
    required this.tooLongLabel,
    required this.cannotPreviewLabel,
    required this.openWithLabel,
    required this.retryLabel,
    required this.fileFailedLabel,
    required this.loadFailedLabel,
    required this.pdfPageLabelBuilder,
  });

  final RequiredPreset<List<MediaSample>> items;
  final int initialIndex;
  final Preset<List<MediaViewerAction>> actions;
  final Preset<List<MediaViewerPreviewer>> previewers;
  final Preset<MediaPlaybackFactory> playbackFactory;
  final bool startFirstClip;
  final Preset<MediaPlayerLabels> playerLabels;
  final Preset<String> semanticLabel;
  final Preset<String> zoomInLabel;
  final Preset<String> zoomOutLabel;
  final Preset<String> nextLabel;
  final Preset<String> previousLabel;
  final Preset<String> moreLabel;
  final Preset<String> videoBadgeLabel;
  final Preset<String Function(int position, int count, MediaViewerItem item)>
  positionLabelBuilder;
  final Preset<String> savedLabel;
  final Preset<String> copiedLabel;
  final Preset<String> noAppLabel;
  final Preset<String Function(String action)> actionFailedLabelBuilder;
  final Preset<String Function(String action)> actionUnsupportedLabelBuilder;
  final Preset<String> emptyFileLabel;
  final Preset<String> tooLongLabel;
  final Preset<String> cannotPreviewLabel;
  final Preset<String> openWithLabel;
  final Preset<String> retryLabel;
  final Preset<String> fileFailedLabel;
  final Preset<String> loadFailedLabel;
  final Preset<String Function(int page, int count)> pdfPageLabelBuilder;
}

/// One picture or file of the catalog's launcher: the thumbnail the page draws and
/// the viewer item it hands `showMediaViewer`.
class MediaSample {
  MediaSample({
    required this.id,
    required this.name,
    this.picture,
    this.file,
    this.isVideo = false,
    this.isFileItem = false,
    this.source,
    this.captionTracks = const [],
    this.initialCaptionTrack,
    this.previewHash,
    this.caption,
    this.title,
    this.subtitle,
    this.isLabelled = false,
    this.load = SampleLoad.instant,
  }) : assert(picture != null || file != null, 'A picture, a file, or both.');

  /// Tells this sample from the others of its set; also its shared element tag's key.
  final String id;

  /// The thumbnail's alt text, and the item's screen-reader name when
  /// [isLabelled].
  final SampleText name;

  /// The item's picture, or a file item's cover.
  final ImageProvider? picture;

  /// The file the ready actions take. With no [picture], or with
  /// [isFileItem], it makes the sample a file item.
  final MediaViewerFile? file;

  /// Whether a sample with a [picture] is a file item with that cover.
  final bool isFileItem;

  /// Where a clip plays from; null plays [file].
  final MediaSource? source;

  /// The caption tracks of a video, and the one it starts with.
  final List<MediaCaptionTrack> captionTracks;
  final MediaCaptionTrack? initialCaptionTrack;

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
      ? LoadingPicture(picture!, load)
      : picture!;

  /// This sample without its title and subtitle.
  MediaSample untitled() => MediaSample(
    id: id,
    name: name,
    picture: picture,
    file: file,
    isVideo: isVideo,
    isFileItem: isFileItem,
    source: source,
    captionTracks: captionTracks,
    initialCaptionTrack: initialCaptionTrack,
    previewHash: previewHash,
    caption: caption,
    isLabelled: isLabelled,
    load: load,
  );

  /// The viewer item of this sample, carrying [tag]; a slow one gets a new
  /// load each time, so its preview shows on every open.
  MediaViewerItem toItem(BuildContext context, Object? tag) {
    final label = isLabelled ? name.of(context) : null;
    final text = caption?.of(context);
    final titleText = title?.of(context);
    final subtitleText = subtitle?.of(context);
    if (file case final file? when picture == null || isFileItem) {
      return MediaViewerItem.file(
        file,
        cover: picture,
        preview: ThumbHashImage.tryParse(previewHash),
        source: source,
        captionTracks: captionTracks,
        initialCaptionTrack: initialCaptionTrack,
        caption: text,
        title: titleText ?? file.name,
        subtitle: subtitleText,
        semanticLabel: label,
        tag: tag,
      );
    }
    final itemPicture = switch (load) {
      SampleLoad.slow => LoadingPicture(picture!, load),
      SampleLoad.instant || SampleLoad.fails || SampleLoad.never => thumbnail,
    };
    final preview = ThumbHashImage.tryParse(previewHash);
    return isVideo
        ? MediaViewerItem.video(
            itemPicture,
            file: file,
            source: source,
            captionTracks: captionTracks,
            initialCaptionTrack: initialCaptionTrack,
            preview: preview,
            caption: text,
            title: titleText,
            subtitle: subtitleText,
            semanticLabel: label,
            tag: tag,
          )
        : MediaViewerItem.image(
            itemPicture,
            file: file,
            preview: preview,
            caption: text,
            title: titleText,
            subtitle: subtitleText,
            semanticLabel: label,
            tag: tag,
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
const _sunsetHash = 'F2gOPYp3iHeJeIeAeId3eoh2gIgH';

/// The ThumbHash of the ocean picture.
const _oceanHash = 'nnUNBYKHh3iPiHh4eIiIeHiPeAh3';

/// The ThumbHash of the checkerboard.
const _checkerHash = 'pccJVxRwd3ePiIiHiIiIiIiISAh4cHgI';

/// The file of the asset at [path], under [name].
MediaViewerFile _assetFile(String path, String name) =>
    MediaViewerFile.load((_) async {
      final data = await rootBundle.load(path);
      return Uint8List.sublistView(data);
    }, name: name);

final _sunsetFile = _assetFile(_sunsetPath, 'sunset.png');

final _oceanFile = _assetFile(_oceanPath, 'ocean.png');

final _sunset = MediaSample(
  id: 'sunset',
  name: const SampleText(th: 'พระอาทิตย์ตกที่อ่าว', en: 'Sunset over the bay'),
  picture: const AssetImage(_sunsetPath),
  file: _sunsetFile,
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
  file: _oceanFile,
  caption: const SampleText(th: 'คลื่นเล็กยามเช้า', en: 'Small waves at dawn'),
  title: const SampleText(th: 'มาลี', en: 'Mali'),
  subtitle: const SampleText(th: 'วันนี้ 06:12', en: 'Today, 06:12'),
);

final _checker = MediaSample(
  id: 'checker',
  name: const SampleText(th: 'ลายตารางหมากรุก', en: 'Checkerboard'),
  picture: const AssetImage(_checkerPath),
  file: _assetFile(_checkerPath, 'checkerboard.png'),
);

final _clip = MediaSample(
  id: 'clip',
  name: const SampleText(th: 'คลิปล่องเรือ', en: 'Boat trip clip'),
  picture: const AssetImage(_oceanPath),
  file: _clipFile,
  isVideo: true,
  caption: const SampleText(th: 'ล่องเรือ 0:42', en: 'Boat trip, 0:42'),
  title: const SampleText(th: 'ชาติ', en: 'Chart'),
  subtitle: const SampleText(th: 'เมื่อวาน 20:30', en: 'Yesterday, 20:30'),
);

/// The asset of [source], one of the catalog's sample clips.
String _assetOf(MediaSource source) => (source as MediaAssetSource).name;

/// The clips of the Playground's `Clips` set: each way a clip arrives, a
/// failing one, and a sound with and without a cover.
final _clipSamples = <MediaSample>[
  MediaSample(
    id: 'clip-asset',
    name: const SampleText(th: 'วิดีโอจากแอสเซต', en: 'Video from an asset'),
    picture: const AssetImage(_oceanPath),
    previewHash: _oceanHash,
    file: _clipFile,
    source: sampleVideoSource,
    isVideo: true,
    caption: const SampleText(th: 'วิดีโอจากแอสเซต', en: 'Video from an asset'),
  ),
  MediaSample(
    id: 'clip-loader',
    name: const SampleText(th: 'วิดีโอจากตัวโหลด', en: 'Video from a loader'),
    picture: const AssetImage(_sunsetPath),
    previewHash: _sunsetHash,
    file: _assetFile(_assetOf(sampleVideoSource), 'lake.mp4'),
    isVideo: true,
    caption: const SampleText(
      th: 'โหลดไฟล์ก่อนเมื่อกดเล่น',
      en: 'The file loads at the first play',
    ),
  ),
  MediaSample(
    id: 'clip-fails',
    name: const SampleText(th: 'วิดีโอที่เล่นไม่ได้', en: 'A video that fails'),
    picture: const AssetImage(_checkerPath),
    previewHash: _checkerHash,
    file: MediaViewerFile.load(
      (_) async => throw StateError('The sample clip is unreachable.'),
      name: 'lost-clip.mp4',
    ),
    isVideo: true,
    caption: const SampleText(
      th: 'โหลดไม่สำเร็จ มีปุ่มลองใหม่',
      en: 'A load that fails, with Retry',
    ),
  ),
  MediaSample(
    id: 'audio-cover',
    name: const SampleText(th: 'เสียงมีปก', en: 'Audio with a cover'),
    picture: const AssetImage(_sunsetPath),
    previewHash: _sunsetHash,
    file: _assetFile(_assetOf(sampleAudioSource), 'soft-tones.mp3'),
    source: sampleAudioSource,
    isFileItem: true,
    caption: const SampleText(th: 'เสียงมีปก', en: 'Audio with a cover'),
  ),
  MediaSample(
    id: 'audio-plain',
    name: const SampleText(th: 'เสียงไม่มีปก', en: 'Audio with no cover'),
    file: _assetFile(_assetOf(sampleAudioSource), 'voice-note.mp3'),
    caption: const SampleText(th: 'เสียงไม่มีปก', en: 'Audio with no cover'),
  ),
  MediaSample(
    id: 'clip-captions',
    name: const SampleText(th: 'วิดีโอมีคำบรรยาย', en: 'Video with captions'),
    picture: const AssetImage(_oceanPath),
    previewHash: _oceanHash,
    file: _clipFile,
    source: sampleVideoSource,
    captionTracks: sampleCaptionTracks,
    initialCaptionTrack: sampleCaptionTracks.first,
    isVideo: true,
    caption: const SampleText(
      th: 'คำบรรยายภาษาอังกฤษและไทย',
      en: 'English and Thai captions',
    ),
  ),
];

final _slowSunset = MediaSample(
  id: 'slow-sunset',
  name: const SampleText(th: 'ภาพที่โหลดช้า', en: 'A slow picture'),
  picture: const AssetImage(_sunsetPath),
  file: _sunsetFile,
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

/// A clip its engine opens with no load first.
final mediaSourceClipSample = _clipSamples.first;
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
  RequiredPreset('Clips', (context) => _clipSamples),
  RequiredPreset('One image', (context) => [_sunset]),
  RequiredPreset('Gallery without titles', (context) => mediaUntitledSamples),
  RequiredPreset('Slow to load', (context) => [_slowSunset, _ocean]),
  RequiredPreset('With a failed item', (context) => mediaFailingGallerySamples),
  RequiredPreset('Files', (context) => mediaFileSamples),
];

const _shareLabel = SampleText(th: 'แชร์', en: 'Share');
const _deleteLabel = SampleText(th: 'ลบ', en: 'Delete');

/// `None`, then a share and a delete action, each reporting its press, then
/// the ready actions the viewer runs and reports on itself.
final mediaActionPresets = <Preset<List<MediaViewerAction>>>[
  const Preset.none(),
  Preset('Share and delete', mediaActions),
  Preset('Ready actions', mediaReadyActions),
];

/// `None`, then the PDF previewer of the opt-in package.
final mediaPreviewerPresets = <Preset<List<MediaViewerPreviewer>>>[
  const Preset.none(),
  Preset('PDF', (context) => const [MediaViewerPdfPreviewer()]),
];

/// Download, Share, Copy, Open with, and Delete, which removes the item from
/// the viewer and shows `'Delete called'` in the page's report.
List<MediaViewerAction> mediaReadyActions(
  BuildContext context, {
  bool isConfirmed = true,
}) {
  final reportDelete = reportCallback(context, 'Delete');
  return [
    MediaViewerActions.download(),
    MediaViewerActions.share(),
    MediaViewerActions.copy(),
    MediaViewerActions.openWith(),
    MediaViewerAction.ready(
      MediaViewerDeleteAction(
        confirm: isConfirmed,
        onDelete: (item) async {
          reportDelete();
          return true;
        },
      ),
    ),
  ];
}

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

/// `None`, then the ready factory of the opt-in package, which plays the
/// sample clips on their engine.
final mediaPlaybackFactoryPresets = <Preset<MediaPlaybackFactory>>[
  const Preset.none(),
  Preset('Ready factory', (context) => const MediaFilePlaybackFactory()),
];

/// Plays a clip of every scene but the Playground on a sample controller, which
/// opens no engine.
const MediaPlaybackFactory mediaSampleFactory = _SampleFactory();

class _SampleFactory implements MediaPlaybackFactory {
  const _SampleFactory();

  @override
  VideoPlaybackController createVideo(MediaSource source) =>
      // Past its start, or the viewer holds the bar back as for a clip that
      // has not moved.
      SampleVideoController(const MediaPlaybackValue(position: samplePosition));

  @override
  MediaPlaybackController createAudio(MediaSource source) =>
      SamplePlaybackController(const MediaPlaybackValue());
}

/// As [mediaSampleFactory], but every video fails.
const MediaPlaybackFactory mediaFailingFactory = _FailingFactory();

class _FailingFactory extends _SampleFactory {
  const _FailingFactory();

  @override
  VideoPlaybackController createVideo(MediaSource source) =>
      SampleFailingVideoController();
}

/// `None`, which reads the built-in words, then words of the app's own.
final mediaPlayerLabelsPresets = <Preset<MediaPlayerLabels>>[
  const Preset.none(),
  Preset(
    'Sample words',
    (context) => MediaPlayerLabels(
      play: const SampleText(th: 'เล่นคลิป', en: 'Play the clip').of(context),
      pause: const SampleText(th: 'หยุดคลิป', en: 'Pause the clip').of(context),
    ),
  ),
];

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

final mediaSavedLabelPresets = _labelPresets(
  const SampleText(th: 'เก็บลงเครื่องแล้ว', en: 'Kept on this device'),
);

final mediaCopiedLabelPresets = _labelPresets(
  const SampleText(th: 'พร้อมวางแล้ว', en: 'Ready to paste'),
);

final mediaNoAppLabelPresets = _labelPresets(
  const SampleText(th: 'ยังไม่มีแอปสำหรับไฟล์นี้', en: 'Install an app first'),
);

const _failedWord = SampleText(th: 'ทำไม่สำเร็จ:', en: 'Did not work:');

/// `None`, which reads the built-in text, then a builder of the app's own that
/// words the action's name.
final mediaActionFailedLabelPresets = <Preset<String Function(String action)>>[
  const Preset.none(),
  Preset('Did not work: Copy', (context) {
    final word = _failedWord.of(context);
    return (action) => '$word $action';
  }),
];

const _unsupportedWord = SampleText(
  th: 'ไฟล์นี้ใช้ไม่ได้กับ:',
  en: 'Not for this file:',
);

/// `None`, which reads the built-in text, then a builder of the app's own that
/// words the action's name.
final mediaActionUnsupportedLabelPresets =
    <Preset<String Function(String action)>>[
      const Preset.none(),
      Preset('Not for this file: Copy', (context) {
        final word = _unsupportedWord.of(context);
        return (action) => '$word $action';
      }),
    ];

final mediaEmptyFileLabelPresets = _labelPresets(
  const SampleText(th: 'ไม่มีข้อความในไฟล์', en: 'No text in this file'),
);

final mediaTooLongLabelPresets = _labelPresets(
  const SampleText(
    th: 'แสดงแค่ช่วงต้นของไฟล์',
    en: 'Only the start of the file shows',
  ),
);

final mediaCannotPreviewLabelPresets = _labelPresets(
  const SampleText(th: 'เปิดดูที่นี่ไม่ได้', en: 'No preview here'),
);

final mediaOpenWithLabelPresets = _labelPresets(
  const SampleText(th: 'เปิดในแอปอื่น', en: 'Open in another app'),
);

final mediaRetryLabelPresets = _labelPresets(
  const SampleText(th: 'โหลดอีกครั้ง', en: 'Load again'),
);

final mediaFileFailedLabelPresets = _labelPresets(
  const SampleText(th: 'ไฟล์นี้มีปัญหา', en: 'Something is wrong with it'),
);

final mediaLoadFailedLabelPresets = _labelPresets(
  const SampleText(th: 'โหลดไฟล์ไม่สำเร็จ', en: 'The file did not arrive'),
);

const _sheetWord = SampleText(th: 'แผ่นที่', en: 'Sheet');

/// `None`, which reads the built-in page phrase, then a builder of the app's
/// own that words the one-based page and the page count.
final mediaPdfPageLabelPresets = <Preset<String Function(int page, int count)>>[
  const Preset.none(),
  Preset('Sheet 2/3', (context) {
    final word = _sheetWord.of(context);
    return (page, count) => '$word $page/$count';
  }),
];

// MARK: - File samples

/// Comfortably over the 512 KiB the viewer's text page shows.
const _longTextBytes = 600 * 1024;

const _picturePath = 'assets/sample_sunset.png';

const _svg =
    '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24">'
    '<circle cx="12" cy="12" r="10"/></svg>';

const _notes =
    'Trip notes\n\nบันทึกการเดินทาง\n\n'
    '08:00 Meet at the pier.\n09:30 The boat leaves.\n'
    '12:00 Lunch on the island.\n';

/// Made up lines, numbered so the cut shows where it falls.
final _longText = () {
  final log = StringBuffer();
  for (var line = 1; log.length < _longTextBytes; line++) {
    log.writeln('$line: a sample log line that fills the file past the cap');
  }
  return utf8.encode(log.toString());
}();

/// A PDF of three A6 pages, each with one line of text.
final _pdf = () {
  const lines = ['Day 1: the pier', 'Day 2: the island', 'Day 3: home'];
  final kids = [
    for (var page = 0; page < lines.length; page++) '${4 + page * 2} 0 R',
  ];
  final objects = [
    '<</Type/Catalog/Pages 2 0 R>>',
    '<</Type/Pages/Count ${lines.length}/Kids[${kids.join(' ')}]>>',
    '<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>',
    for (final (page, line) in lines.indexed) ...[
      '<</Type/Page/Parent 2 0 R/MediaBox[0 0 298 420]'
          '/Resources<</Font<</F 3 0 R>>>>/Contents ${5 + page * 2} 0 R>>',
      _pdfText('BT /F 24 Tf 32 340 Td ($line) Tj ET'),
    ],
  ];
  final file = StringBuffer('%PDF-1.4\n');
  final offsets = <String>[];
  for (final (index, object) in objects.indexed) {
    offsets.add('${file.length}'.padLeft(10, '0'));
    file.write('${index + 1} 0 obj\n$object\nendobj\n');
  }
  final table = file.length;
  file.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets) {
    file.write('$offset 00000 n \n');
  }
  file.write(
    'trailer\n<</Size ${objects.length + 1}/Root 1 0 R>>\n'
    'startxref\n$table\n%%EOF\n',
  );
  return utf8.encode('$file');
}();

String _pdfText(String commands) =>
    '<</Length ${commands.length}>>\nstream\n$commands\nendstream';

final _notesFile = MediaViewerFile.bytes(
  utf8.encode(_notes),
  name: 'trip-notes.txt',
);

final _pdfFile = MediaViewerFile.bytes(_pdf, name: 'itinerary.pdf');

final _clipFile = _assetFile(_assetOf(sampleVideoSource), 'boat-trip.mp4');

final _zipFile = MediaViewerFile.bytes(Uint8List(4096), name: 'backup.zip');

final _emptyFile = MediaViewerFile.bytes(Uint8List(0), name: 'empty.txt');

final _longFile = MediaViewerFile.bytes(_longText, name: 'long-log.log');

final _failingFile = MediaViewerFile.load(
  (_) async => throw StateError('The sample file is unreachable.'),
  name: 'unreachable.txt',
);

/// A text, a PDF, a video file's mark, and the cannot-preview card, one page
/// of each.
final mediaTextSample = _fileSample(
  'text',
  _notesFile,
  const SampleText(th: 'ไฟล์ข้อความ', en: 'A text file'),
);
final mediaPdfSample = _fileSample(
  'pdf',
  _pdfFile,
  const SampleText(th: 'ไฟล์ PDF สามหน้า', en: 'A PDF of three pages'),
);
final mediaMarkSample = _fileSample(
  'mark',
  _clipFile,
  const SampleText(th: 'ไฟล์วิดีโอไม่มีปก', en: 'Video with no cover'),
);
final mediaCardSample = _fileSample(
  'card',
  _zipFile,
  const SampleText(th: 'ไฟล์ที่ไม่รู้จักชนิด', en: 'An unknown kind'),
);

/// A file item for each line the viewer's file labels name.
final mediaFileSamples = <MediaSample>[
  mediaTextSample,
  mediaPdfSample,
  mediaMarkSample,
  mediaCardSample,
  _fileSample(
    'empty',
    _emptyFile,
    const SampleText(th: 'ไฟล์ข้อความว่าง', en: 'An empty text file'),
  ),
  _fileSample(
    'long',
    _longFile,
    const SampleText(
      th: 'ข้อความยาวเกินเพดาน ถูกตัดท้าย',
      en: 'A text over the cap, cut at the end',
    ),
  ),
  _fileSample(
    'failing',
    _failingFile,
    const SampleText(
      th: 'โหลดไม่สำเร็จ มีปุ่มลองใหม่',
      en: 'A load that fails, with Retry',
    ),
  ),
];

MediaSample _fileSample(String id, MediaViewerFile file, SampleText name) =>
    MediaSample(id: id, name: name, file: file, caption: name);

/// One item per page of the files example, each a file but the slow picture,
/// built afresh so a slow or failing load runs again on the next open.
List<MediaViewerItem> mediaFileItems(BuildContext context) {
  MediaViewerItem item(
    MediaViewerFile file,
    SampleText caption, {
    ImageProvider? preview,
  }) => MediaViewerItem.file(
    file,
    preview: preview,
    title: file.name,
    caption: caption.of(context),
  );

  return [
    item(
      MediaViewerFile.load((_) async {
        await Future<void>.delayed(SampleLoad.slowDelay);
        final data = await rootBundle.load(_picturePath);
        return data.buffer.asUint8List();
      }, name: 'sunset.png'),
      const SampleText(
        th: 'ไฟล์รูปที่โหลดช้า แถบรูปย่อเห็นภาพเบลอก่อนภาพจริง',
        en: 'A slow image file, blurred in the strip until it loads',
      ),
      preview: ThumbHashImage.tryParse(_sunsetHash),
    ),
    MediaViewerItem.image(
      LoadingPicture(const AssetImage(_oceanPath), SampleLoad.slow),
      file: _oceanFile,
      title: _oceanFile.name,
      caption: const SampleText(
        th: 'รูปที่โหลดช้าและไม่มีพรีวิว แสดงตัวหมุนจนกว่าภาพจะมา',
        en: 'A slow picture with no preview, so a spinner shows until it loads',
      ).of(context),
    ),
    item(
      MediaViewerFile.bytes(utf8.encode(_svg), name: 'logo.svg'),
      const SampleText(
        th: 'ไฟล์ SVG แสดงการ์ดที่พรีวิวไม่ได้',
        en: 'An SVG file shows the cannot-preview card',
      ),
    ),
    item(_notesFile, const SampleText(th: 'ไฟล์ข้อความ', en: 'A text file')),
    item(
      _emptyFile,
      const SampleText(th: 'ไฟล์ข้อความว่าง', en: 'An empty text file'),
    ),
    item(
      _longFile,
      const SampleText(
        th: 'ข้อความยาวเกินเพดาน ถูกตัดท้าย',
        en: 'A text over the cap, cut at the end',
      ),
    ),
    item(
      MediaViewerFile.bytes(
        // 0xFF starts no UTF-8 character.
        Uint8List.fromList(const [0x48, 0x69, 0xFF, 0xFE]),
        name: 'broken.txt',
      ),
      const SampleText(
        th: 'ข้อความที่ไม่ใช่ UTF-8',
        en: 'A text that is not UTF-8',
      ),
    ),
    item(
      MediaViewerFile.bytes(Uint8List(1024), name: 'voice-memo.mp3'),
      const SampleText(th: 'ไฟล์เสียงไม่มีปก', en: 'Audio with no cover'),
    ),
    item(
      _clipFile,
      const SampleText(th: 'ไฟล์วิดีโอไม่มีปก', en: 'Video with no cover'),
    ),
    item(
      _pdfFile,
      const SampleText(
        th: 'ไฟล์ PDF แสดงเมื่อเปิดตัวพรีวิว',
        en: 'A PDF, which shows with the previewer on',
      ),
    ),
    item(
      MediaViewerFile.bytes(utf8.encode('%PDF-1.4'), name: 'ticket.pdf'),
      const SampleText(th: 'PDF ที่เสีย', en: 'A broken PDF'),
    ),
    item(
      _zipFile,
      const SampleText(th: 'ไฟล์ที่ไม่รู้จักชนิด', en: 'An unknown kind'),
    ),
    item(
      MediaViewerFile.bytes(Uint8List(2048), name: 'lease.docx'),
      const SampleText(th: 'ไฟล์เอกสาร', en: 'A document'),
    ),
    item(
      _failingFile,
      const SampleText(
        th: 'โหลดไม่สำเร็จ มีปุ่มลองใหม่',
        en: 'A load that fails, with Retry',
      ),
    ),
  ];
}
