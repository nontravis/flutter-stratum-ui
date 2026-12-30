import 'dart:async' show unawaited;

import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart'
    show MediaViewerPdfPreviewer;
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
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
import 'media_preview_knobs.dart';
import 'media_viewer_knobs.dart';
import 'open_in_stage.dart';

part 'media_preview.stories.g.dart';
part 'media_preview.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumMediaPreview(
  item: MediaViewerItem.image(AssetImage('assets/sample_sunset.png')),
  semanticLabel: 'Product tour',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002652-81831',
  ),
  usage: _$usage,
  dos: [
    'Use it for a file in an upload row, so the user can check it or take it '
        'out before sending.',
    'Use it for the picture or clip of a popover, a rich tooltip, or a '
        'marketing modal.',
    'Show the file name and the remove button in an upload row only.',
    'Name a picture by what it shows.',
    'Pass playbackFactory so a press on a video or audio preview plays it.',
  ],
  donts: [
    'Use it for an attachment in a sent message; use the chat attachments '
        'instead.',
    'Use it for a picture in page content that never opens; use StratumImage '
        'or StratumVideo instead.',
    'Name a picture by its file name alone.',
  ],
  accessibility: [
    'A preview that opens reads as one button, such as "Open picture, Product '
        'tour"; the word follows the item: picture, video, audio, or file.',
    'A preview that plays on a press reads "Play video" or "Play audio" and '
        'its name, so sound never comes unasked.',
    'A preview that does not open reads as an image with its label and takes '
        'no Tab stop.',
    'The file name is read whole when it shows cut.',
    'A picture that cannot be shown keeps the file name on screen, so two '
        'failed files can be told apart.',
    'While it loads, the name ends in "Loading" and the percent; on a picture '
        'that cannot be shown, in "Cannot preview". Both keep the Tab stop and '
        'read as disabled.',
    'The remove button comes right after the preview, reads "Remove" and the '
        'name, and answers 44 px on iOS and 48 px on Android though it draws '
        '24 px.',
    'Enter or Space opens the preview; Esc closes the viewer and focus returns '
        'to the preview.',
    'With reduced motion the preview fades into the viewer in place of '
        'enlarging. So does a preview that draws something else than the '
        "viewer's page, such as a text file's lines.",
  ],
);

const meta = Meta(StratumMediaPreview.new, argsType: MediaPreviewKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Media preview',
  path: CatalogFolder.mediaViewer,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The side of an upload row or Variants box, in px.
const _boxSide = 100.0;

/// The side of the preview the Accessibility scenarios and the lone examples
/// draw, in px.
const _sceneSide = 160.0;

/// The side of a file list's preview, in px.
const _listSide = 64.0;

/// A fresh set of knobs: one per constructor param, in constructor order.
MediaPreviewKnobsArgs _knobs() => MediaPreviewKnobsArgs(
  item: requiredPresetKnob('item', mediaPreviewItemPresets),
  semanticLabel: presetKnob('semanticLabel', mediaPreviewSemanticLabelPresets),
  fileName: presetKnob('fileName', mediaPreviewFileNamePresets),
  opensViewer: BoolArg(true, name: 'opensViewer'),
  playbackFactory: presetKnob('playbackFactory', mediaPlaybackFactoryPresets),
  openLabel: presetKnob('openLabel', mediaPreviewOpenLabelPresets),
  removeLabel: presetKnob('removeLabel', mediaPreviewRemoveLabelPresets),
  loadingLabel: presetKnob('loadingLabel', mediaPreviewLoadingLabelPresets),
  cannotPreviewLabel: presetKnob(
    'cannotPreviewLabel',
    mediaPreviewCannotPreviewLabelPresets,
  ),
  progress: presetKnob('progress', mediaPreviewProgressPresets),
  ratio: EnumArg<StratumMediaRatio>(
    StratumMediaRatio.square,
    name: 'ratio',
    values: StratumMediaRatio.values,
  ),
  customWidth: presetKnob('customWidth', mediaPreviewCustomWidthPresets),
  customHeight: presetKnob('customHeight', mediaPreviewCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: FullWidgetState.values,
  ),
  loading: BoolArg(false, name: 'loading'),
  removable: BoolArg(false, name: 'removable'),
  replacesOpening: BoolArg(false, name: 'replacesOpening'),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
MediaPreviewKnobsArgs _fixedKnobs() => MediaPreviewKnobsArgs.fixed(
  item: mediaPreviewItemPresets.first,
  semanticLabel: mediaPreviewSemanticLabelPresets.first,
  fileName: mediaPreviewFileNamePresets.first,
  openLabel: mediaPreviewOpenLabelPresets.first,
  removeLabel: mediaPreviewRemoveLabelPresets.first,
  loadingLabel: mediaPreviewLoadingLabelPresets.first,
  cannotPreviewLabel: mediaPreviewCannotPreviewLabelPresets.first,
  progress: mediaPreviewProgressPresets.first,
  customWidth: mediaPreviewCustomWidthPresets.first,
  customHeight: mediaPreviewCustomHeightPresets.first,
  playbackFactory: mediaPlaybackFactoryPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumMediaPreview _frameChild(
  BuildContext context,
  MediaPreviewKnobsArgs args,
) => const StratumMediaPreview(
  item: MediaViewerItem.image(
    AssetImage('assets/sample_sunset.png'),
    semanticLabel: 'Sunset over the bay',
  ),
);

/// The preview with every knob's value; the default press opens the viewer.
StratumMediaPreview _playground(
  BuildContext context,
  MediaPreviewKnobsArgs args,
) => StratumMediaPreview(
  item: args.item.valueOf(context),
  semanticLabel: args.semanticLabel.build(context),
  fileName: args.fileName.build(context),
  opensViewer: args.opensViewer,
  playbackFactory: args.playbackFactory.build(context),
  openLabel: args.openLabel.build(context),
  removeLabel: args.removeLabel.build(context),
  loadingLabel: args.loadingLabel.build(context),
  cannotPreviewLabel: args.cannotPreviewLabel.build(context),
  progress: args.progress.build(context),
  ratio: args.ratio,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  state: args.state,
  loading: args.loading,
  // A preview that does not open refuses a press callback.
  onPressed: args.replacesOpening && args.opensViewer
      ? reportCallback(context, 'onPressed')
      : null,
  onRemove: args.removable ? reportCallback(context, 'onRemove') : null,
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playground,
);

/// [openInStage] with the clip of [item] started, on the sample controller.
///
/// A preview's own `playbackFactory` opens on the root navigator, outside the
/// toolbar settings, so a scene plays through its press handler.
VoidCallback _playInStage(BuildContext context, MediaViewerItem item) =>
    () => unawaited(
      showMediaViewer(
        context,
        items: [item],
        playbackFactory: mediaSampleFactory,
        startFirstClip: true,
        useRootNavigator: false,
      ),
    );

/// What a preview that plays through [_playInStage] reads, as one with its own
/// `playbackFactory` does.
///
/// A video of these scenes has no file, and an audio item is one.
String _playLabel(BuildContext context, MediaViewerItem item, String? name) {
  final labels = builtInLabelsOf(context);
  final shown = name ?? item.semanticLabel ?? item.file?.name;
  final isVideo = item.file == null;
  if (shown == null) {
    return isVideo
        ? labels.mediaPreviewPlayVideo
        : labels.mediaPreviewPlayAudio;
  }
  return isVideo
      ? labels.mediaPreviewPlayVideoNamed(shown)
      : labels.mediaPreviewPlayAudioNamed(shown);
}

/// One preview of a [side] square that opens its viewer inside the story, and
/// with [plays] starts its clip there.
Widget _box(
  BuildContext context,
  MediaViewerItem item, {
  double side = _boxSide,
  String? semanticLabel,
  String? fileName,
  FullWidgetState state = FullWidgetState.normal,
  bool loading = false,
  double? progress,
  VoidCallback? onRemove,
  bool plays = false,
}) => fixedBox(
  width: side,
  height: side,
  child: StratumMediaPreview(
    item: item,
    semanticLabel: semanticLabel,
    fileName: fileName,
    state: state,
    loading: loading,
    progress: progress,
    openLabel: plays
        ? _playLabel(
            context,
            item,
            semanticLabel ?? item.semanticLabel ?? fileName,
          )
        : null,
    onPressed: plays ? _playInStage(context, item) : openInStage(context, item),
    onRemove: onRemove,
  ),
);

/// One kind of a Variants section: how to build its item, and its name.
class _Kind {
  const _Kind(
    this.type,
    this.fileName,
    this.item, {
    required this.nodes,
    this.failingItem,
    this.plays = false,
  });

  /// The Figma `type` value.
  final String type;
  final String fileName;
  final MediaViewerItem Function(BuildContext context, Object tag) item;

  /// The item whose picture fails; null for a kind with no picture.
  final MediaViewerItem Function(BuildContext context, Object tag)? failingItem;

  /// Whether a press plays the kind's clip.
  final bool plays;

  /// The Figma node of each `state` value the kind can reach.
  final Map<String, String> nodes;
}

/// The kinds of the Variants story, in Figma order.
final _kinds = [
  _Kind(
    'IMAGE',
    'beach.jpg',
    mediaImageSample.toItem,
    failingItem: mediaFailedSample.toItem,
    nodes: const {
      'NORMAL': '40002652:81832',
      'HOVERED': '40002652:92128',
      'PRESSED': '40002652:92224',
      'LOADING': '40002652:81834',
      'ERROR': '40002652:91786',
    },
  ),
  _Kind(
    'FILE',
    'report.pdf',
    mediaPdfSample.toItem,
    nodes: const {
      'NORMAL': '40002652:81836',
      'HOVERED': '40002652:92132',
      'PRESSED': '40002652:92228',
      'LOADING': '40002652:91839',
    },
  ),
  _Kind(
    'VIDEO',
    'clip.mp4',
    (context, tag) => mediaClipItem(context, tag: tag),
    failingItem: (context, tag) =>
        mediaClipItem(context, poster: mediaFailedSample.thumbnail, tag: tag),
    plays: true,
    nodes: const {
      'NORMAL': '40002652:91941',
      'HOVERED': '40002652:92130',
      'PRESSED': '40002652:92226',
      'LOADING': '40002652:91943',
      'ERROR': '40002652:91945',
    },
  ),
  _Kind(
    'AUDIO',
    'voice-memo.m4a',
    (context, tag) => mediaAudioItem.copyWith(tag: tag),
    plays: true,
    nodes: const {
      'NORMAL': '40002652:92886',
      'HOVERED': '40002652:92888',
      'PRESSED': '40002652:92890',
      'LOADING': '40002652:92892',
    },
  ),
  _Kind(
    'TXT',
    'trip-notes.txt',
    mediaNotesItem,
    nodes: const {
      'NORMAL': '40002652:93625',
      'HOVERED': '40002652:93629',
      'PRESSED': '40002652:93633',
      'LOADING': '40002652:93637',
    },
  ),
];

/// The cells of one [kind]: each Figma variant with its name and remove button,
/// then the looks Figma draws no variant for. A kind with no picture has no
/// ERROR cell, since nothing in it can fail.
List<VariantCell> _cells(BuildContext context, _Kind kind) {
  VariantCell cell(
    String caption, {
    MediaViewerItem Function(BuildContext context, Object tag)? item,
    FullWidgetState state = FullWidgetState.normal,
    bool named = false,
    bool removable = true,
    bool loading = false,
    double? progress,
  }) => VariantCell(
    caption: caption,
    child: _box(
      context,
      (item ?? kind.item)(context, '${kind.type} $caption'),
      fileName: named ? kind.fileName : null,
      state: state,
      loading: loading,
      progress: progress,
      onRemove: removable ? () {} : null,
      plays: kind.plays,
    ),
  );
  String drawn(String state) =>
      '$state (type=${kind.type}, state=$state, node ${kind.nodes[state]})';
  final failingItem = kind.failingItem;
  return [
    cell(drawn('NORMAL'), named: true),
    cell(drawn('HOVERED'), named: true, state: FullWidgetState.hovered),
    cell(drawn('PRESSED'), named: true, state: FullWidgetState.pressed),
    cell(drawn('LOADING'), loading: true),
    if (failingItem != null)
      cell(drawn('ERROR'), item: failingItem, named: true),
    cell('No name, no remove button', removable: false),
    cell('LOADING, 40% done', loading: true, progress: 0.4),
  ];
}

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => VariantsGrid(
    sections: [
      for (final kind in _kinds)
        VariantSection(
          title: 'type: ${kind.type}',
          cells: _cells(context, kind),
        ),
    ],
  ),
);

const _photoName = SampleText(th: 'ชายหาด.jpg', en: 'beach.jpg');

/// The image preview the Accessibility scenarios draw, with a name and a
/// remove button; a scene draws it in several stages, so each takes its own
/// context as its tag.
Widget _accessible(BuildContext context) => Builder(
  builder: (stage) => _box(
    stage,
    mediaImageSample.toItem(stage, stage),
    side: _sceneSide,
    fileName: _photoName.of(stage),
    onRemove: () {},
  ),
);

/// The built-in Thai words the preview draws for a picture it cannot show.
final _thaiCannotPreview = builtInLabelsFor(const Locale('th'))
    .mediaViewerCannotPreview;

/// The states the High contrast scenario shows, each with its cue that is no
/// color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'แถบความคืบหน้าและเปอร์เซ็นต์',
      en: 'The bar and the percent',
    ),
    build: (context) => _box(
      context,
      mediaImageSample.toItem(context, 'contrast loading'),
      side: _sceneSide,
      loading: true,
      progress: 0.4,
      onRemove: () {},
    ),
  ),
  AccessibilityState(
    name: SampleText(th: _thaiCannotPreview, en: 'Cannot preview'),
    cue: SampleText(
      th: 'ข้อความ "$_thaiCannotPreview" เหนือชื่อไฟล์',
      en: 'The words "Cannot preview" over the file name',
    ),
    build: (context) => _box(
      context,
      mediaFailedSample.toItem(context, 'contrast failed'),
      side: _sceneSide,
      fileName: _photoName.of(context),
      onRemove: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'วิดีโอ', en: 'Video'),
    cue: const SampleText(th: 'รูปสามเหลี่ยมเล่น', en: 'The play glyph'),
    build: (context) => _box(
      context,
      mediaClipItem(context, tag: 'contrast video'),
      side: _sceneSide,
      plays: true,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เสียง', en: 'Audio'),
    cue: const SampleText(th: 'รูปโน้ตดนตรี', en: 'The note'),
    build: (context) => _box(
      context,
      mediaAudioItem.copyWith(tag: 'contrast audio'),
      side: _sceneSide,
      plays: true,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ไฟล์', en: 'File'),
    cue: const SampleText(
      th: 'เครื่องหมายบอกชนิดไฟล์',
      en: 'The mark of the file kind',
    ),
    build: (context) => _box(
      context,
      mediaPdfSample.toItem(context, 'contrast file'),
      side: _sceneSide,
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accessible,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _uploadScenario = 'Chat: files waiting in an upload row';
const _launchScenario = 'Launch: a clip in a marketing card';
const _contractScenario = 'Contracts: a PDF the app opens';
const _teamScenario = 'Team: a photo that does not open';
const _filesScenario = 'Files: one of each kind';

/// One file of the upload row.
class _Upload {
  const _Upload(this.id, this.item, {this.fileName, this.progress});

  final String id;
  final MediaViewerItem Function(BuildContext context, Object tag) item;
  final String? fileName;

  /// The share sent of a file on its way; null when it has arrived.
  final double? progress;
}

final _uploads = [
  _Upload('photo', mediaImageSample.toItem),
  _Upload('report', mediaPdfSample.toItem, fileName: 'report.pdf'),
  _Upload('notes', mediaNotesItem),
  _Upload(
    'sending',
    (context, tag) => MediaViewerItem.file(mediaCardSample.file!, tag: tag),
    progress: 0.4,
  ),
  _Upload('beach', mediaFailedSample.toItem, fileName: 'beach.jpg'),
  _Upload('pier', mediaFailedSample.toItem, fileName: 'pier.jpg'),
];

/// A row of files about to be sent; each remove button takes its file out.
class _UploadRow extends StatefulWidget {
  const _UploadRow();

  @override
  State<_UploadRow> createState() => _UploadRowState();
}

class _UploadRowState extends State<_UploadRow> {
  final _files = [..._uploads];

  @override
  Widget build(BuildContext context) {
    final gap = context.theme.space.sm;
    return ColumnLayout(
      scroll: const Scroll(),
      crossAxisAlignment: CrossAxisAlignment.start,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        WrapLayout(
          gap: gap,
          runGap: gap,
          children: [
            for (final file in _files)
              KeyedSubtree(
                key: ValueKey(file.id),
                child: _box(
                  context,
                  file.item(context, 'upload ${file.id}'),
                  fileName: file.fileName,
                  loading: file.progress != null,
                  progress: file.progress,
                  onRemove: () => setState(() => _files.remove(file)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Widget _uploadScene(BuildContext context) => const _UploadRow();

const _launchTitle = SampleText(th: 'ตัวแก้ไขใหม่', en: 'A new editor');
const _launchText = SampleText(
  th: 'ดูคลิปสั้นว่าตัวแก้ไขใหม่ทำอะไรได้บ้าง',
  en: 'Watch a short clip of what the new editor does.',
);
const _launchAction = SampleText(th: 'ลองใช้', en: 'Try it');
const _launchLabel = SampleText(th: 'ตัวแก้ไขใหม่', en: 'New editor');

/// The widest the marketing card draws, in px.
const _cardWidth = 420.0;

Widget _launchScene(BuildContext context) {
  final item = mediaClipItem(
    context,
    semanticLabel: _launchLabel.of(context),
    tag: 'launch clip',
  );
  return ColumnLayout(
    scroll: const Scroll(),
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      ContainerLayout(
        style: const WidgetStyle(width: _cardWidth),
        child: StratumMarketingModal(
          title: _launchTitle.of(context),
          description: _launchText.of(context),
          position: StratumMarketingModalPosition.top,
          primaryButton: StratumButton(
            label: _launchAction.of(context),
            onPressed: reportCallback(context, 'Try it'),
          ),
          media: StratumMediaPreview(
            item: item,
            ratio: StratumMediaRatio.r16x10,
            openLabel: _playLabel(context, item, null),
            onPressed: _playInStage(context, item),
          ),
        ),
      ),
    ],
  );
}

const _contractLabel = SampleText(th: 'สัญญา', en: 'Contract');
const _contractHint = SampleText(
  th: 'แตะเพื่ออ่านสัญญา',
  en: 'Tap to read the contract',
);

/// [preview] over [caption], padded from the stage's edges.
Widget _captioned(BuildContext context, Widget preview, SampleText caption) =>
    ColumnLayout(
      scroll: const Scroll(),
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [preview, Text(caption.of(context))],
    );

Widget _contractScene(BuildContext context) {
  final item = MediaViewerItem.file(
    MediaViewerFile.bytes(
      mediaSampleBytes(mediaPdfSample),
      name: 'contract.pdf',
    ),
    title: 'contract.pdf',
    tag: 'contract',
  );
  return _captioned(
    context,
    fixedBox(
      width: _sceneSide,
      height: _sceneSide,
      child: StratumMediaPreview(
        item: item,
        semanticLabel: _contractLabel.of(context),
        onPressed: openInStage(
          context,
          item,
          previewers: const [MediaViewerPdfPreviewer()],
        ),
      ),
    ),
    _contractHint,
  );
}

const _teamLabel = SampleText(th: 'ภาพทีมงาน', en: 'Team photo');
const _teamCaption = SampleText(th: 'ทีมออกแบบ', en: 'The design team');

Widget _teamScene(BuildContext context) => _captioned(
  context,
  fixedBox(
    width: _sceneSide,
    height: _sceneSide,
    child: StratumMediaPreview(
      item: mediaImageSample.toItem(context, 'team'),
      semanticLabel: _teamLabel.of(context),
      opensViewer: false,
    ),
  ),
  _teamCaption,
);

/// The files of the file list, each with the name its row shows.
final _listed = [
  (
    name: const SampleText(th: 'รูปภาพ', en: 'Picture'),
    item: mediaImageSample.toItem,
    plays: false,
  ),
  (
    name: const SampleText(th: 'วิดีโอ', en: 'Video'),
    item: (BuildContext context, Object tag) =>
        mediaClipItem(context, tag: tag),
    plays: true,
  ),
  (
    name: const SampleText(th: 'เสียง', en: 'Audio'),
    item: (BuildContext context, Object tag) =>
        mediaAudioItem.copyWith(tag: tag),
    plays: true,
  ),
  (
    name: const SampleText(th: 'ข้อความ', en: 'Text'),
    item: mediaNotesItem,
    plays: false,
  ),
  (
    name: const SampleText(th: 'PDF', en: 'PDF'),
    item: mediaPdfSample.toItem,
    plays: false,
  ),
  (
    name: const SampleText(th: 'ไฟล์อื่น', en: 'Other file'),
    item: mediaCardSample.toItem,
    plays: false,
  ),
];

Widget _filesScene(BuildContext context) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    for (final file in _listed)
      RowLayout(
        mainAxisSize: MainAxisSize.min,
        gap: context.theme.space.md,
        children: [
          _box(
            context,
            file.item(context, 'list ${file.name.en}'),
            side: _listSide,
            plays: file.plays,
          ),
          Flexible(child: Text(file.name.of(context))),
        ],
      ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _uploadScenario, scene: _uploadScene),
    ExampleScenario(name: _launchScenario, scene: _launchScene),
    ExampleScenario(name: _contractScenario, scene: _contractScene),
    ExampleScenario(name: _teamScenario, scene: _teamScene),
    ExampleScenario(name: _filesScenario, scene: _filesScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
