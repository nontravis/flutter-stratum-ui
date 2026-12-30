import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../control/media_player_presets.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'media_viewer_knobs.dart';

/// One field per `StratumMediaPreview` constructor param, the `argsType` of its
/// stories, then a helper for each of the two callbacks that change what it
/// does.
class MediaPreviewKnobs {
  const MediaPreviewKnobs({
    required this.item,
    required this.semanticLabel,
    required this.fileName,
    this.opensViewer = true,
    required this.playbackFactory,
    required this.openLabel,
    required this.removeLabel,
    required this.loadingLabel,
    required this.cannotPreviewLabel,
    required this.progress,
    this.ratio = StratumMediaRatio.square,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.loading = false,
    this.removable = false,
    this.replacesOpening = false,
  });

  final RequiredPreset<MediaViewerItem> item;
  final Preset<String> semanticLabel;
  final Preset<String> fileName;
  final bool opensViewer;
  final Preset<MediaPlaybackFactory> playbackFactory;
  final Preset<String> openLabel;
  final Preset<String> removeLabel;
  final Preset<String> loadingLabel;
  final Preset<String> cannotPreviewLabel;
  final Preset<double> progress;
  final StratumMediaRatio ratio;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool loading;

  /// Whether `onRemove` is set, which draws the remove button.
  final bool removable;

  /// Whether `onPressed` is set, in place of opening the viewer.
  final bool replacesOpening;
}

/// The picture of a file that has a cover.
const _coverPath = 'assets/sample_sunset.png';

/// The bytes of the file of [sample], which holds them in memory.
Uint8List mediaSampleBytes(MediaSample sample) =>
    (sample.file! as MediaViewerBytesFile).bytes;

final _audioFile = MediaViewerFile.bytes(
  Uint8List(2048),
  name: 'voice-memo.m4a',
);

/// The item of an audio file with no cover, which plays the sample sound.
final mediaAudioItem = MediaViewerItem.file(
  _audioFile,
  source: sampleAudioSource,
);

/// A video item that plays the sample clip, under [poster].
MediaViewerItem mediaClipItem(
  BuildContext context, {
  ImageProvider? poster,
  String? semanticLabel,
  Object? tag,
}) => MediaViewerItem.video(
  poster ?? mediaVideoSample.picture!,
  source: sampleVideoSource,
  semanticLabel: semanticLabel ?? mediaVideoSample.name.of(context),
  tag: tag,
);

const _notes = SampleText(
  th: 'บันทึกการเดินทาง\n\n08:00 พบกันที่ท่าเรือ\n09:30 เรือออกจากท่า',
  en: 'Trip notes\n\n08:00 Meet at the pier.\n09:30 The boat leaves.',
);

/// The bytes of a text file in the toolbar's language, so its first lines
/// read in that language.
Uint8List _noteBytes(BuildContext context) => utf8.encode(_notes.of(context));

/// The item of a text file held in memory, carrying [tag].
MediaViewerItem mediaNotesItem(BuildContext context, Object? tag) =>
    MediaViewerItem.file(
      MediaViewerFile.bytes(_noteBytes(context), name: 'trip-notes.txt'),
      title: 'trip-notes.txt',
      tag: tag,
    );

/// The items the `item` knob picks from, one per look.
final mediaPreviewItemPresets = <RequiredPreset<MediaViewerItem>>[
  RequiredPreset('Image', (context) => mediaImageSample.toItem(context, null)),
  RequiredPreset('Video', mediaClipItem),
  RequiredPreset('Audio', (context) => mediaAudioItem),
  RequiredPreset('Text file', (context) => mediaNotesItem(context, null)),
  RequiredPreset(
    'PDF',
    (context) => MediaViewerItem.file(mediaPdfSample.file!),
  ),
  RequiredPreset(
    'Other file',
    (context) => MediaViewerItem.file(mediaCardSample.file!),
  ),
  RequiredPreset(
    'File with a cover',
    (context) => MediaViewerItem.file(
      mediaCardSample.file!,
      cover: const AssetImage(_coverPath),
      semanticLabel: _coverLabel.of(context),
    ),
  ),
  RequiredPreset('Text file behind a loader', (context) {
    final bytes = _noteBytes(context);
    return MediaViewerItem.file(
      MediaViewerFile.load((_) async => bytes, name: 'trip-notes.txt'),
    );
  }),
  RequiredPreset(
    'Picture that fails',
    (context) => MediaViewerItem.image(
      mediaFailedSample.thumbnail,
      semanticLabel: mediaFailedSample.name.of(context),
    ),
  ),
];

const _coverLabel = SampleText(
  th: 'ปกไฟล์สำรองข้อมูล',
  en: 'Cover of a backup file',
);

/// `None`, which builds no value, then a text of the app's own.
List<Preset<String>> _textPresets(SampleText text) => [
  const Preset.none(),
  Preset('Sample text', text.of),
];

final mediaPreviewSemanticLabelPresets = _textPresets(
  const SampleText(th: 'ภาพจากทริป', en: 'A photo from the trip'),
);

final mediaPreviewFileNamePresets = _textPresets(
  const SampleText(
    th: 'รายงานการเดินทางประจำปี-ฉบับสุดท้าย.pdf',
    en: 'annual-trip-report-final.pdf',
  ),
);

final mediaPreviewOpenLabelPresets = _textPresets(
  const SampleText(th: 'ดูไฟล์แนบ', en: 'See the attachment'),
);

final mediaPreviewRemoveLabelPresets = _textPresets(
  const SampleText(th: 'เอาไฟล์แนบออก', en: 'Take the attachment out'),
);

final mediaPreviewLoadingLabelPresets = _textPresets(
  const SampleText(th: 'กำลังส่ง', en: 'Sending'),
);

final mediaPreviewCannotPreviewLabelPresets = _textPresets(
  const SampleText(th: 'ดูไม่ได้', en: 'No preview'),
);

/// `None`, which moves the bar with no end, then a share done.
final mediaPreviewProgressPresets = <Preset<double>>[
  const Preset.none(),
  Preset('0.4', (context) => 0.4),
  Preset('1', (context) => 1),
];

final mediaPreviewCustomWidthPresets = customSizePresets([64, 100, 160]);

final mediaPreviewCustomHeightPresets = customSizePresets([64, 100, 160]);
