import 'dart:async' show unawaited;

import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart'
    show ModalLayout;
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_confirm.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart'
    show MediaViewerPdfPreviewer;
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'image_knobs.dart' show samplePicturePath;
import 'media_viewer_knobs.dart';

part 'media_viewer.stories.g.dart';
part 'media_viewer.stories.usage.g.dart';

@UsageExample.run()
void _example(BuildContext context) => showMediaViewer(
  context,
  items: [
    MediaViewerItem.image(
      AssetImage('assets/sample_sunset.png'),
      caption: 'The bay at dusk',
      title: 'Mali',
      subtitle: 'Today, 18:05',
      tag: 'sunset',
    ),
    MediaViewerItem.video(
      AssetImage('assets/sample_ocean.png'),
      caption: 'Boat trip, 0:42',
    ),
  ],
  actions: [
    MediaViewerAction(
      icon: PhosphorIconsRegular.shareNetwork,
      label: 'Share',
      onPressed: (item) {},
    ),
  ],
  useRootNavigator: false,
);

final _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Open it with showMediaViewer from the screen holding the thumbnails; '
        'it fills the whole window as a route and completes when it closes.',
    'Give an item a tag and a widget on the opener\'s screen the same tag, '
        'wrapped in a SharedElement, so the viewer enlarges from it.',
    'Pass any ImageProvider; for a picture from a web address that keeps a '
        'copy on the device, pass a StratumNetworkImage.',
    'Give an item a ThumbHash or a small preview so a slow picture shows '
        'something while it loads.',
    'Pass your own actions; the viewer only calls onPressed with the item in '
        'view.',
    'List a ready action, such as Delete, Download, or Copy, when the viewer '
        'should run it and report the outcome.',
    'List MediaViewerPdfPreviewer in previewers to show a PDF; without it a '
        'PDF shows the cannot-preview card.',
    'Pass playbackFactory: MediaFilePlaybackFactory() of '
        'flutter_stratum_ui_media to play a video or a sound in place.',
    'Mute a clip that starts by itself: with startFirstClip, pass a factory '
        'whose controller had setMuted(true), since a browser may refuse to '
        'start one with sound.',
  ],
  donts: [
    'Pass an empty list; a debug build fails an assertion and a release '
        'build opens nothing.',
    'Expect it to save, share, forward, or delete on its own; it does so '
        'only through an action you list.',
    'Expect it to play a video or a sound without a playbackFactory; a clip '
        'then shows its poster or cover, or its file mark.',
  ],
  accessibility: [
    'A screen reader reads a modal route, then one node per item, which '
        'offers next, previous, zoom, and close as actions; every other '
        'action stays a button on the bar or in More.',
    'Tab cycles inside the viewer; Esc closes it and the arrow keys page, '
        'zoom, and pan.',
    'A clip that plays in place reads as one group with the name of its item, '
        'and its controls come after it.',
    'On a clip, Space or K plays and pauses, M mutes, F opens full screen, and '
        'C turns captions on or off. On a clip that is not zoomed, Up and '
        'Down change the volume and Left and Right page. With the focus on '
        'the scrubber all four arrows seek, and on the volume slider they '
        'change the volume; else on a zoomed clip they pan.',
    'Every drag or pinch has a button or key: zoom buttons, the thumbnail '
        'strip, and the close button.',
    'The previous and next buttons show for a mouse or trackpad that moves, '
        'for focus that keys moved onto one, and for a screen reader, never '
        'for a finger or a stylus.',
    'Reduced motion fades the open and jumps paging, zoom, and the chrome.',
    'The chrome draws in the dark theme tokens on black, whatever the '
        'app\'s theme mode.',
  ],
);

const meta = Meta(MediaViewer.new, argsType: MediaViewerKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Media viewer',
  path: CatalogFolder.mediaViewer,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The side of a launcher thumbnail, in px.
const _thumbnailSide = 72.0;

/// The height the inline viewer of an Accessibility scene draws at, in px.
const _viewerHeight = 480.0;

const _openViewer = SampleText(th: 'เปิดตัวดูภาพ', en: 'Open the viewer');

/// [child] on a navigator of its own under a Toast host, so the viewer it
/// opens there sits under that host too, as a ready action needs.
Widget _ownNavigator(Widget child) => StratumToastHost(
  child: Navigator(
    onDidRemovePage: (_) {},
    pages: [MaterialPage<void>(child: child)],
  ),
);

/// Opens the viewer on [items] at [index]; each story chooses the other
/// arguments of `showMediaViewer`.
typedef _OpenViewer = Future<void> Function(
  BuildContext context,
  List<MediaViewerItem> items,
  int index,
);

/// A grid of thumbnails, each in a [SharedElement], whose tap opens the viewer
/// on its picture, and, with [startIndex] set, a button that opens it at that
/// index.
///
/// Every launcher makes its own tags, so two launchers on one screen
/// never share one.
class _MediaLauncher extends StatefulWidget {
  const _MediaLauncher({
    required this.samples,
    required this.open,
    this.startIndex,
  });

  final List<MediaSample> samples;
  final _OpenViewer open;
  final int? startIndex;

  @override
  State<_MediaLauncher> createState() => _MediaLauncherState();
}

class _MediaLauncherState extends State<_MediaLauncher> {
  final _tags = <String, Object>{};

  Object _tagOf(MediaSample sample) => _tags.putIfAbsent(sample.id, Object.new);

  void _open(BuildContext context, int index) {
    final items = [
      for (final sample in widget.samples)
        sample.toItem(context, _tagOf(sample)),
    ];
    unawaited(widget.open(context, items, index));
  }

  Widget _picture(BuildContext context, MediaSample sample) {
    final name = sample.name.of(context);
    if (sample case MediaSample(picture: null, :final file?)) {
      return Semantics(
        label: name,
        child: MediaViewerFileMark(file: file, size: _thumbnailSide),
      );
    }
    return sample.isVideo
        ? StratumVideo(poster: sample.thumbnail, semanticLabel: name)
        : StratumImage(
            image: sample.thumbnail,
            semanticLabel: name,
            thumbHash: sample.previewHash,
          );
  }

  Widget _thumbnail(BuildContext context, int index) {
    final sample = widget.samples[index];
    return fixedBox(
      width: _thumbnailSide,
      height: _thumbnailSide,
      child: StratumInkWell(
        semantics: const SemanticsProperties(button: true),
        onTap: () => _open(context, index),
        child: SharedElement(
          tag: _tagOf(sample),
          child: _picture(context, sample),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gap = context.theme.space.sm;
    final startIndex = widget.startIndex;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: gap,
      children: [
        WrapLayout(
          gap: gap,
          runGap: gap,
          children: [
            for (var i = 0; i < widget.samples.length; i++)
              _thumbnail(context, i),
          ],
        ),
        if (startIndex != null)
          StratumButton(
            label: _openViewer.of(context),
            onPressed: () => _open(context, startIndex),
          ),
      ],
    );
  }
}

/// A fresh set of knobs: one per constructor param, in constructor order.
MediaViewerKnobsArgs _knobs() => MediaViewerKnobsArgs(
  items: requiredPresetKnob('items', mediaSetPresets),
  initialIndex: IntArg(
    0,
    name: 'initialIndex',
    style: const SliderIntArgStyle(min: 0, max: 6, divisions: 6),
  ),
  actions: presetKnob('actions', mediaActionPresets),
  previewers: presetKnob('previewers', mediaPreviewerPresets),
  playbackFactory: presetKnob('playbackFactory', mediaPlaybackFactoryPresets),
  startFirstClip: BoolArg(false, name: 'startFirstClip'),
  playerLabels: presetKnob('playerLabels', mediaPlayerLabelsPresets),
  semanticLabel: presetKnob('semanticLabel', mediaSemanticLabelPresets),
  zoomInLabel: presetKnob('zoomInLabel', mediaZoomInLabelPresets),
  zoomOutLabel: presetKnob('zoomOutLabel', mediaZoomOutLabelPresets),
  nextLabel: presetKnob('nextLabel', mediaNextLabelPresets),
  previousLabel: presetKnob('previousLabel', mediaPreviousLabelPresets),
  moreLabel: presetKnob('moreLabel', mediaMoreLabelPresets),
  videoBadgeLabel: presetKnob('videoBadgeLabel', mediaVideoBadgeLabelPresets),
  positionLabelBuilder: presetKnob(
    'positionLabelBuilder',
    mediaPositionLabelPresets,
  ),
  savedLabel: presetKnob('savedLabel', mediaSavedLabelPresets),
  copiedLabel: presetKnob('copiedLabel', mediaCopiedLabelPresets),
  noAppLabel: presetKnob('noAppLabel', mediaNoAppLabelPresets),
  actionFailedLabelBuilder: presetKnob(
    'actionFailedLabelBuilder',
    mediaActionFailedLabelPresets,
  ),
  actionUnsupportedLabelBuilder: presetKnob(
    'actionUnsupportedLabelBuilder',
    mediaActionUnsupportedLabelPresets,
  ),
  emptyFileLabel: presetKnob('emptyFileLabel', mediaEmptyFileLabelPresets),
  tooLongLabel: presetKnob('tooLongLabel', mediaTooLongLabelPresets),
  cannotPreviewLabel: presetKnob(
    'cannotPreviewLabel',
    mediaCannotPreviewLabelPresets,
  ),
  openWithLabel: presetKnob('openWithLabel', mediaOpenWithLabelPresets),
  retryLabel: presetKnob('retryLabel', mediaRetryLabelPresets),
  fileFailedLabel: presetKnob('fileFailedLabel', mediaFileFailedLabelPresets),
  loadFailedLabel: presetKnob('loadFailedLabel', mediaLoadFailedLabelPresets),
  pdfPageLabelBuilder: presetKnob(
    'pdfPageLabelBuilder',
    mediaPdfPageLabelPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
MediaViewerKnobsArgs _fixedKnobs() => MediaViewerKnobsArgs.fixed(
  items: mediaSetPresets.first,
  actions: mediaActionPresets.first,
  previewers: mediaPreviewerPresets.first,
  playbackFactory: mediaPlaybackFactoryPresets.first,
  playerLabels: mediaPlayerLabelsPresets.first,
  semanticLabel: mediaSemanticLabelPresets.first,
  zoomInLabel: mediaZoomInLabelPresets.first,
  zoomOutLabel: mediaZoomOutLabelPresets.first,
  nextLabel: mediaNextLabelPresets.first,
  previousLabel: mediaPreviousLabelPresets.first,
  moreLabel: mediaMoreLabelPresets.first,
  videoBadgeLabel: mediaVideoBadgeLabelPresets.first,
  positionLabelBuilder: mediaPositionLabelPresets.first,
  savedLabel: mediaSavedLabelPresets.first,
  copiedLabel: mediaCopiedLabelPresets.first,
  noAppLabel: mediaNoAppLabelPresets.first,
  actionFailedLabelBuilder: mediaActionFailedLabelPresets.first,
  actionUnsupportedLabelBuilder: mediaActionUnsupportedLabelPresets.first,
  emptyFileLabel: mediaEmptyFileLabelPresets.first,
  tooLongLabel: mediaTooLongLabelPresets.first,
  cannotPreviewLabel: mediaCannotPreviewLabelPresets.first,
  openWithLabel: mediaOpenWithLabelPresets.first,
  retryLabel: mediaRetryLabelPresets.first,
  fileFailedLabel: mediaFileFailedLabelPresets.first,
  loadFailedLabel: mediaLoadFailedLabelPresets.first,
  pdfPageLabelBuilder: mediaPdfPageLabelPresets.first,
);

/// The page widget Widgetbook's builder must return; the stories show their
/// own layout through `setup`, which drops this child.
MediaViewer _frameChild(BuildContext context, MediaViewerKnobsArgs args) =>
    MediaViewer(
      items: const [MediaViewerItem.image(AssetImage(samplePicturePath))],
    );

/// The launcher the Playground shows: the knobs' set as thumbnails, and
/// `showMediaViewer` called with the knobs' other values.
Widget _playgroundLauncher(BuildContext context, MediaViewerKnobsArgs args) {
  final samples = args.items.valueOf(context);
  return _MediaLauncher(
    samples: samples,
    startIndex: args.initialIndex.clamp(0, samples.length - 1),
    open: (context, items, index) => showMediaViewer(
      context,
      items: items,
      initialIndex: index,
      actions: args.actions.build(context) ?? const [],
      previewers: args.previewers.build(context) ?? const [],
      playbackFactory: args.playbackFactory.build(context),
      startFirstClip: args.startFirstClip,
      playerLabels: args.playerLabels.build(context),
      semanticLabel: args.semanticLabel.build(context),
      zoomInLabel: args.zoomInLabel.build(context),
      zoomOutLabel: args.zoomOutLabel.build(context),
      nextLabel: args.nextLabel.build(context),
      previousLabel: args.previousLabel.build(context),
      moreLabel: args.moreLabel.build(context),
      videoBadgeLabel: args.videoBadgeLabel.build(context),
      positionLabelBuilder: args.positionLabelBuilder.build(context),
      savedLabel: args.savedLabel.build(context),
      copiedLabel: args.copiedLabel.build(context),
      noAppLabel: args.noAppLabel.build(context),
      actionFailedLabelBuilder: args.actionFailedLabelBuilder.build(context),
      actionUnsupportedLabelBuilder: args.actionUnsupportedLabelBuilder.build(
        context,
      ),
      emptyFileLabel: args.emptyFileLabel.build(context),
      tooLongLabel: args.tooLongLabel.build(context),
      cannotPreviewLabel: args.cannotPreviewLabel.build(context),
      openWithLabel: args.openWithLabel.build(context),
      retryLabel: args.retryLabel.build(context),
      fileFailedLabel: args.fileFailedLabel.build(context),
      loadFailedLabel: args.loadFailedLabel.build(context),
      pdfPageLabelBuilder: args.pdfPageLabelBuilder.build(context),
      useRootNavigator: false,
    ),
  );
}

final $Playground = _Story(
  args: _knobs(),
  builder: _frameChild,
  setup: (context, child, args) => alignedPlaygroundSetup(
    context,
    _ownNavigator(Center(child: _playgroundLauncher(context, args))),
    args,
    Alignment.center,
  ),
);

/// A launcher over the one [sample], opening the viewer with no extras.
Widget _kindCell(MediaSample sample) => _MediaLauncher(
  samples: [sample],
  open: (context, items, index) => showMediaViewer(
    context,
    items: items,
    initialIndex: index,
    playbackFactory: mediaSampleFactory,
    useRootNavigator: false,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'kind',
        cells: [
          VariantCell(caption: 'image', child: _kindCell(mediaImageSample)),
          VariantCell(caption: 'video', child: _kindCell(mediaVideoSample)),
          VariantCell(
            caption: 'slow picture, preview first',
            child: _kindCell(mediaSlowSample),
          ),
          VariantCell(
            caption: 'failed picture',
            child: _kindCell(mediaFailedSample),
          ),
        ],
      ),
    ],
  ),
);

/// The viewer itself, drawn in place at [_viewerHeight], over [samples], with
/// a share action and a Delete whose press asks first.
Widget _inlineViewer(
  List<MediaSample> samples, {
  MediaPlaybackFactory playbackFactory = mediaSampleFactory,
  bool startFirstClip = false,
}) => Builder(
  builder: (context) => fixedBox(
    height: _viewerHeight,
    child: MediaViewer(
      items: [for (final sample in samples) sample.toItem(context, null)],
      playbackFactory: playbackFactory,
      startFirstClip: startFirstClip,
      actions: [
        MediaViewerAction(
          icon: PhosphorIconsRegular.shareNetwork,
          label: _share.of(context),
          onPressed: (item) {},
        ),
        MediaViewerAction.ready(
          MediaViewerDeleteAction(onDelete: (item) async => true),
        ),
      ],
      previewers: const [MediaViewerPdfPreviewer()],
    ),
  ),
);

const _share = SampleText(th: 'แชร์', en: 'Share');

Widget _accessible(BuildContext context) => _inlineViewer([
  ...mediaGallerySamples,
  mediaMarkSample,
  mediaCardSample,
  mediaTextSample,
  mediaPdfSample,
]);

const _deletePrompt = SampleText(
  th: 'ลบรายการนี้ใช่ไหม',
  en: 'Delete this item?',
);
const _delete = SampleText(th: 'ลบ', en: 'Delete');
const _cancel = SampleText(th: 'ยกเลิก', en: 'Cancel');

/// The question Delete asks, drawn in place in its modal layout.
Widget _inlineDeletePrompt(BuildContext context) => ModalLayout(
  showClose: false,
  body: MediaViewerDeletePrompt(
    prompt: _deletePrompt.of(context),
    deleteLabel: _delete.of(context),
    cancelLabel: _cancel.of(context),
    autofocus: false,
    onAnswered: (_) {},
  ),
);

/// The states the High contrast scenario shows, each with its cue that is no
/// color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ภาพที่โหลดไม่ได้', en: 'Failed picture'),
    cue: const SampleText(
      th: 'ไอคอนและข้อความ "ไม่พบรูปภาพ" แทนภาพ',
      en: 'The icon and the failed text in place of the picture',
    ),
    build: (context) => _inlineViewer([mediaFailedSample]),
  ),
  AccessibilityState(
    name: const SampleText(th: 'รายการวิดีโอ', en: 'Video item'),
    cue: const SampleText(
      th: 'ปุ่มเล่นบนโปสเตอร์',
      en: 'The play button over the poster',
    ),
    build: (context) => _inlineViewer([mediaVideoSample]),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คลิปที่เล่นไม่ได้', en: 'Clip that failed'),
    cue: const SampleText(
      th: 'ข้อความบอกว่าเล่นไม่ได้และปุ่ม "ลองใหม่"',
      en: 'The failure message and the Retry button',
    ),
    build: (context) => _inlineViewer(
      [mediaSourceClipSample],
      playbackFactory: mediaFailingFactory,
      startFirstClip: true,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'หน้าไฟล์', en: 'File page'),
    cue: const SampleText(
      th: 'เครื่องหมายไฟล์พร้อมชนิดของไฟล์',
      en: 'The file mark with the kind of the file',
    ),
    build: (context) => _inlineViewer([mediaMarkSample]),
  ),
  AccessibilityState(
    name: const SampleText(
      th: 'การ์ดที่พรีวิวไม่ได้',
      en: 'Cannot-preview card',
    ),
    cue: const SampleText(
      th: 'ชื่อไฟล์ ขนาด และข้อความบอกว่าพรีวิวไม่ได้',
      en: 'The name, the size, and a line that says so',
    ),
    build: (context) => _inlineViewer([mediaCardSample]),
  ),
  AccessibilityState(
    name: const SampleText(th: 'หน้าข้อความ', en: 'Text page'),
    cue: const SampleText(
      th: 'ข้อความของไฟล์ เลือกและเลื่อนได้',
      en: 'The text of the file, which selects and scrolls',
    ),
    build: (context) => _inlineViewer([mediaTextSample]),
  ),
  AccessibilityState(
    name: const SampleText(th: 'หน้า PDF', en: 'PDF page'),
    cue: const SampleText(
      th: 'หน้าของไฟล์ อ่านว่าหน้าที่เท่าไรจากกี่หน้า',
      en: 'The pages of the file, each read as its page of the count',
    ),
    build: (context) => _inlineViewer([mediaPdfSample]),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำถามก่อนลบ', en: 'Delete prompt'),
    cue: const SampleText(
      th: 'คำถามและชื่อปุ่ม "ลบ" กับ "ยกเลิก"',
      en: 'The question and the words on Delete and Cancel',
    ),
    build: _inlineDeletePrompt,
  ),
];

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(th: 'บีบนิ้วเพื่อซูม', en: 'Pinch to zoom'),
    alternative: SampleText(
      th: 'ปุ่มขยายและย่อ หรือกด + และ -',
      en: 'the zoom in and zoom out buttons, or the + and - keys',
    ),
  ),
  GestureAlternative(
    gesture: SampleText(th: 'ปัดซ้ายหรือขวา', en: 'Swipe sideways'),
    alternative: SampleText(
      th: 'แถบภาพย่อ ปุ่มลูกศร หรือปุ่มก่อนหน้าและถัดไปเมื่อใช้เมาส์',
      en:
          'the thumbnails, the arrow keys, or, with a mouse, the previous and '
          'next buttons',
    ),
  ),
  GestureAlternative(
    gesture: SampleText(th: 'ปัดลงเพื่อปิด', en: 'Swipe down to close'),
    alternative: SampleText(
      th: 'ปุ่มปิด หรือกด Esc',
      en: 'the close button, or Esc',
    ),
  ),
  GestureAlternative(
    gesture: SampleText(th: 'แตะสองครั้งเพื่อซูม', en: 'Double tap to zoom'),
    alternative: SampleText(
      th: 'ปุ่มขยาย และปุ่มย่อกลับเป็น 1 เท่า',
      en: 'the zoom in button, and the zoom out button back to 1×',
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accessible,
    wrap: (_, child) => StratumToastHost(child: child!),
    states: _contrastStates,
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _chatScenario = 'Chat: tap a photo in a message';
const _galleryScenario = 'Photo library: open a gallery grid';
const _shopScenario = 'Shop: one product photo with app actions';

const _chatSender = SampleText(th: 'มะลิ', en: 'Mali');
const _chatWidth = 280.0;
const _chatRatio = 4 / 3;

/// The tag a chat photo shares with its item in the viewer.
Object _chatTag(MediaSample sample) => 'chat-${sample.id}';

/// A message holding three photos; a tap opens the viewer at the one tapped,
/// and the photo flies from its tile into the viewer and back.
Widget _chatScene(BuildContext context) {
  final samples = [for (final sample in mediaGallerySamples.take(3)) sample];
  final media = [
    for (final sample in samples)
      StratumChatAttachmentMedia(
        id: sample.id,
        image: sample.picture!,
        aspectRatio: _chatRatio,
        name: '${sample.id}.png',
        tag: _chatTag(sample),
      ),
  ];
  return ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_chatSender.of(context)),
      ContainerLayout(
        style: const WidgetStyle(width: _chatWidth),
        child: StratumMediaAttachment(
          media: media,
          onMediaPressed: (picture) => unawaited(
            showMediaViewer(
              context,
              items: [
                for (final sample in samples)
                  sample.toItem(context, _chatTag(sample)),
              ],
              initialIndex: samples.indexWhere(
                (sample) => sample.id == picture.id,
              ),
              playbackFactory: mediaSampleFactory,
              useRootNavigator: false,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Six pictures in a grid, one that fails among them; each enlarges from its
/// thumbnail and shrinks back to the one in view when the viewer closes.
Widget _galleryScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _MediaLauncher(
    samples: [...mediaGallerySamples, mediaSlowSample, mediaFailedSample],
    open: (context, items, index) => showMediaViewer(
      context,
      items: items,
      initialIndex: index,
      positionLabelBuilder: (position, count, item) =>
          '${_photoWord.of(context)} $position/$count',
      playbackFactory: mediaSampleFactory,
      useRootNavigator: false,
    ),
  ),
);

const _photoWord = SampleText(th: 'รูปที่', en: 'Photo');

/// One product photo opened with the app's own share and delete actions,
/// which report their press under the scene.
Widget _shopScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _MediaLauncher(
    samples: [mediaImageSample],
    startIndex: 0,
    open: (context, items, index) => showMediaViewer(
      context,
      items: items,
      initialIndex: index,
      actions: mediaActions(context),
      playbackFactory: mediaSampleFactory,
      useRootNavigator: false,
    ),
  ),
);

const _filesScenario = 'Cloud storage: preview files and act on them';

const _openFiles = SampleText(th: 'เปิดดูไฟล์', en: 'Open the files');

const _confirmDelete = SampleText(
  th: 'ถามยืนยันก่อนลบ',
  en: 'Confirm before deleting',
);

const _previewPdf = SampleText(th: 'พรีวิวไฟล์ PDF', en: 'Preview PDF files');

/// One file item of every kind, opened with Download, Share, Copy, Open with,
/// and Delete.
///
Widget _filesScene(BuildContext context) =>
    _ownNavigator(const _FilesLauncher());

/// Opens the files viewer, with a toggle for Delete's `confirm` and one for the
/// PDF previewer. The toggles sit in the scene because Widgetbook edits no knob
/// on a scenario.
class _FilesLauncher extends StatefulWidget {
  const _FilesLauncher();

  @override
  State<_FilesLauncher> createState() => _FilesLauncherState();
}

class _FilesLauncherState extends State<_FilesLauncher> {
  bool _isConfirmed = true;
  bool _isPdfShown = true;

  @override
  Widget build(BuildContext context) => Center(
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.md,
      style: const WidgetStyle(width: _chatWidth),
      children: [
        StratumRightToggle(
          value: _isConfirmed,
          label: _confirmDelete.of(context),
          onChanged: (value) => setState(() => _isConfirmed = value ?? true),
        ),
        StratumRightToggle(
          value: _isPdfShown,
          label: _previewPdf.of(context),
          onChanged: (value) => setState(() => _isPdfShown = value ?? true),
        ),
        StratumButton(
          label: _openFiles.of(context),
          onPressed: () => _showFiles(
            context,
            isConfirmed: _isConfirmed,
            isPdfShown: _isPdfShown,
          ),
        ),
      ],
    ),
  );
}

void _showFiles(
  BuildContext context, {
  required bool isConfirmed,
  required bool isPdfShown,
}) {
  unawaited(
    showMediaViewer(
      context,
      items: mediaFileItems(context),
      previewers: [if (isPdfShown) const MediaViewerPdfPreviewer()],
      actions: mediaReadyActions(context, isConfirmed: isConfirmed),
      playbackFactory: mediaSampleFactory,
      useRootNavigator: false,
    ),
  );
}

const _newsScenario = 'News: read a long caption under a photo';

final _newsSample = MediaSample(
  id: 'news',
  name: const SampleText(th: 'อ่าวตอนพลบค่ำ', en: 'The bay at dusk'),
  picture: mediaImageSample.picture,
  previewHash: mediaImageSample.previewHash,
  caption: const SampleText(
    th:
        'ชาวประมงในอ่าวกลับเข้าฝั่งเร็วกว่าปกติในเย็นวันอังคาร หลังกรมอุตุนิยมวิทยาเตือนว่าจะมีลมแรงตลอดคืน '
        'เรือกว่าสี่สิบลำจอดเรียงกันตามแนวเขื่อนกันคลื่น ขณะที่เจ้าของร้านอาหารริมหาดช่วยกันเก็บโต๊ะและผูกผ้าใบ '
        'ผู้ใหญ่บ้านบอกว่าปีนี้มรสุมมาเร็วกว่าปีก่อนเกือบสามสัปดาห์ และหลายครอบครัวยังซ่อมหลังคาไม่เสร็จ '
        'เทศบาลเปิดศาลาประชาคมเป็นที่พักชั่วคราว พร้อมน้ำดื่ม ไฟสำรอง และที่ชาร์จโทรศัพท์ '
        'เรือโดยสารไปเกาะจะหยุดให้บริการจนถึงเช้าวันพฤหัสบดี ผู้ที่จองตั๋วไว้เลื่อนวันเดินทางหรือขอคืนเงินได้ที่ท่าเรือ',
    en:
        'Fishing crews came back into the bay early on Tuesday evening, after '
        'the weather office warned of strong winds through the night. More '
        'than forty boats now sit in a row along the breakwater, while the '
        'owners of the beach restaurants stack tables and lash down their '
        'awnings. The village head says the monsoon has arrived almost three '
        'weeks earlier than last year, and several families are still mending '
        'their roofs. The town has opened the community hall as a shelter.',
  ),
);

/// One photo from a news story, whose caption is longer than the room the
/// viewer gives it, so it scrolls and fades at its end.
Widget _newsScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _MediaLauncher(
    samples: [_newsSample],
    open: (context, items, index) => showMediaViewer(
      context,
      items: items,
      initialIndex: index,
      useRootNavigator: false,
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _chatScenario,
      scene: _chatScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _galleryScenario,
      scene: _galleryScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _shopScenario,
      scene: _shopScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _filesScenario,
      scene: _filesScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _newsScenario,
      scene: _newsScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
