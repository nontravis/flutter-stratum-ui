import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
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

  /// Tells this sample from the others of its set; also its shared element tag's key.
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

  /// The viewer item of this sample, carrying [tag]; a slow one gets a new
  /// load each time, so its preview shows on every open.
  MediaViewerItem toItem(BuildContext context, Object? tag) {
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
            tag: tag,
          )
        : MediaViewerItem.image(
            itemPicture,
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

/// One file item per page of the files example, each built afresh so a slow
/// or failing load runs again on the next open.
List<MediaViewerItem> mediaFileItems(BuildContext context) {
  MediaViewerItem item(MediaViewerFile file, SampleText caption) =>
      MediaViewerItem.file(
        file,
        title: file.name,
        caption: caption.of(context),
      );

  return [
    item(
      MediaViewerFile.load((_) async {
        final data = await rootBundle.load(_picturePath);
        return data.buffer.asUint8List();
      }, name: 'sunset.png'),
      const SampleText(th: 'ไฟล์รูป ซูมได้', en: 'An image file, which zooms'),
    ),
    item(
      MediaViewerFile.bytes(utf8.encode(_svg), name: 'logo.svg'),
      const SampleText(
        th: 'ไฟล์ SVG แสดงการ์ดที่พรีวิวไม่ได้',
        en: 'An SVG file shows the cannot-preview card',
      ),
    ),
    item(
      MediaViewerFile.bytes(utf8.encode(_notes), name: 'trip-notes.txt'),
      const SampleText(th: 'ไฟล์ข้อความ', en: 'A text file'),
    ),
    item(
      MediaViewerFile.bytes(utf8.encode(''), name: 'empty.txt'),
      const SampleText(th: 'ไฟล์ข้อความว่าง', en: 'An empty text file'),
    ),
    item(
      MediaViewerFile.bytes(_longText, name: 'long-log.log'),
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
      MediaViewerFile.bytes(Uint8List(2048), name: 'boat-trip.mp4'),
      const SampleText(th: 'ไฟล์วิดีโอไม่มีปก', en: 'Video with no cover'),
    ),
    item(
      MediaViewerFile.bytes(_pdf, name: 'itinerary.pdf'),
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
      MediaViewerFile.bytes(Uint8List(4096), name: 'backup.zip'),
      const SampleText(th: 'ไฟล์ที่ไม่รู้จักชนิด', en: 'An unknown kind'),
    ),
    item(
      MediaViewerFile.load(
        (_) async => throw StateError('The sample file is unreachable.'),
        name: 'unreachable.txt',
      ),
      const SampleText(
        th: 'โหลดไม่สำเร็จ มีปุ่มลองใหม่',
        en: 'A load that fails, with Retry',
      ),
    ),
  ];
}
