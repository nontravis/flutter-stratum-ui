import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_attachment/stratum_media_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'media_attachment_knobs.dart';

part 'media_attachment.stories.g.dart';
part 'media_attachment.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumMediaAttachment(
  media: sampleAttachmentMedia(context),
  onMediaPressed: (picture) {},
  onOverflowPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000053-677',
  ),
  usage: _$usage,
  dos: [
    'Pass the pictures of one message, each with the aspectRatio of its '
        'file: the box keeps that shape before the picture loads.',
    'Give each picture a caption or a name, so a screen reader reads what '
        'it shows.',
    'Pass onMediaPressed so each picture is a button, then open the picture '
        'in your own viewer; the package never opens one.',
    'Pass moreImagesLabel to name the "+N" badge in your own words for a '
        'screen reader.',
    'Pass onOverflowPressed to let the reader see every picture; without it '
        'the badge is plain text.',
  ],
  donts: [
    'List documents here; the file attachment draws them as names.',
    'Use it to browse pictures at full size; open an image viewer from the '
        'tap.',
    'Spell out the count in the badge; it reads "+2".',
  ],
  accessibility: [
    'Each picture reads its caption, else its file name, as alt text; a '
        'pressable one reads it as an image button.',
    'The badge shows "+2" and reads "2 more images", in English or Thai; '
        'moreImagesLabel replaces that text.',
    'Tab moves across the pictures and then the badge; Enter, Space, or a '
        'tap runs the callback.',
    'Each button keeps the platform\'s smallest tap target.',
  ],
);

const meta = Meta(
  StratumMediaAttachment.new,
  argsType: MediaAttachmentKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Media attachment',
  path: CatalogFolder.chat,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// two helper knobs.
MediaAttachmentKnobsArgs _knobs() => MediaAttachmentKnobsArgs(
  media: RequiredPresetArg(
    mediaAttachmentMediaPresets.last,
    name: 'media',
    values: mediaAttachmentMediaPresets,
  ),
  visible: IntArg(
    3,
    name: 'visible',
    style: const SliderIntArgStyle(min: 1, max: 5, divisions: 4),
  ),
  moreImagesLabel: presetKnob(
    'moreImagesLabel',
    mediaAttachmentMoreImagesLabelPresets,
  ),
  customStyle: presetKnob('customStyle', mediaAttachmentCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
MediaAttachmentKnobsArgs _fixedKnobs() => MediaAttachmentKnobsArgs.fixed(
  media: mediaAttachmentMediaPresets.last,
  moreImagesLabel: mediaAttachmentMoreImagesLabelPresets.first,
  customStyle: mediaAttachmentCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumMediaAttachment _frameChild(
  BuildContext context,
  MediaAttachmentKnobsArgs args,
) => _attachment(context, 3);

/// An attachment of the first [count] sample pictures, its buttons doing
/// nothing.
StratumMediaAttachment _attachment(BuildContext context, int count) =>
    StratumMediaAttachment(
      media: sampleMedia(context, count),
      onMediaPressed: (picture) {},
      onOverflowPressed: () {},
    );

/// An attachment of [media], its buttons doing nothing.
StratumMediaAttachment _shaped(
  BuildContext context,
  List<StratumChatAttachmentMedia> media,
) => StratumMediaAttachment(
  media: media,
  onMediaPressed: (picture) {},
  onOverflowPressed: () {},
);

/// The attachment the Accessibility scenarios draw.
Widget _accessible(BuildContext context) => _attachment(context, 5);

/// The cues the High contrast scenario names beside the badge color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ป้ายจำนวนที่เหลือ', en: 'Overflow badge'),
    cue: const SampleText(th: 'ตัวเลขใน "+2"', en: 'The number in "+2"'),
    build: (context) => _attachment(context, 5),
  ),
];

/// The row by count and shape, the pictures and the badge as buttons or as
/// plain images, then the own looks.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'pictures',
      cells: [
        VariantCell(caption: 'one', child: _attachment(context, 1)),
        VariantCell(
          caption: 'one tall',
          child: _shaped(context, sampleTallMedia(context)),
        ),
        VariantCell(
          caption: 'one wide',
          child: _shaped(context, sampleWideMedia(context)),
        ),
        VariantCell(caption: 'two', child: _attachment(context, 2)),
        VariantCell(caption: 'three', child: _attachment(context, 3)),
        VariantCell(caption: 'four', child: _attachment(context, 4)),
        VariantCell(caption: 'five, visible 3', child: _attachment(context, 5)),
      ],
    ),
    VariantSection(
      title: 'buttons',
      cells: [
        VariantCell(
          caption: 'pictures and badge',
          child: _attachment(context, 5),
        ),
        VariantCell(
          caption: 'pictures only',
          child: StratumMediaAttachment(
            media: sampleMedia(context, 5),
            onMediaPressed: (picture) {},
          ),
        ),
        VariantCell(
          caption: 'plain images',
          child: StratumMediaAttachment(media: sampleMedia(context, 5)),
        ),
      ],
    ),
    VariantSection(
      title: 'custom style',
      cells: [
        for (final preset in mediaAttachmentCustomStylePresets.skip(1))
          VariantCell(
            caption: preset.name,
            child: StratumMediaAttachment(
              media: sampleMedia(context, 5),
              onMediaPressed: (picture) {},
              customStyle: preset.build(context),
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumMediaAttachment(
    media: args.media.valueOf(context),
    visible: args.visible,
    moreImagesLabel: args.moreImagesLabel.build(context),
    customStyle: args.customStyle.build(context),
    onMediaPressed: args.pressable
        ? reportValue(context, 'onMediaPressed')
        : null,
    onOverflowPressed: args.expandable
        ? reportCallback(context, 'onOverflowPressed')
        : null,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accessible,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _tripScenario = 'Messaging - a photo from a trip';
const _ticketScenario = 'Support - a ticket with screenshots';
const _siteScenario = 'Team - site photos from the field';

const _tripText = SampleText(
  th: 'ถึงแล้ว ดูวิวนี่สิ',
  en: 'We made it. Look at this view.',
);
const _ticketText = SampleText(
  th: 'แนบภาพหน้าจอของข้อผิดพลาดมาด้วย',
  en: 'Screenshots of the error are attached.',
);
const _siteText = SampleText(
  th: 'รูปหน้างานวันนี้ ครบทุกจุดแล้ว',
  en: 'Today\'s site photos, every spot covered.',
);

Widget _scene(BuildContext context, SampleText text, Widget attachment) =>
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        StratumSlot(name: text.of(context)),
        attachment,
      ],
    );

Widget _tripScene(BuildContext context) =>
    _scene(context, _tripText, _attachment(context, 1));

Widget _ticketScene(BuildContext context) =>
    _scene(context, _ticketText, _attachment(context, 2));

Widget _siteScene(BuildContext context) =>
    _scene(context, _siteText, _attachment(context, 5));

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _tripScenario, scene: _tripScene),
    ExampleScenario(name: _ticketScenario, scene: _ticketScene),
    ExampleScenario(name: _siteScenario, scene: _siteScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
