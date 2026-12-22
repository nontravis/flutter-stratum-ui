import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/components/form/stepper/stepper.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/image_knobs.dart'
    show sampleOceanPath, samplePicturePath, sampleSunsetPath;
import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart' show exampleSetup;
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'popover_knobs.dart';

part 'popover.stories.g.dart';
part 'popover.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumPopover(
  title: 'Filters',
  description: 'Narrow the list to what you need.',
  primaryLabel: 'Apply',
  secondaryLabel: 'Reset',
  onPrimaryPressed: () {},
  onSecondaryPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?'
    'node-id=40000541-125322',
  ),
  usage: _$usage,
  dos: [
    'Use it when a control opens details or a quick task, such as a short '
        'form or a few options, and the user then returns to the page.',
    'Write the title in a short phrase of five words or fewer, in sentence '
        'case, and the description in one to three sentences.',
    'Give it one main action: a primary button, or, when it confirms a '
        'destructive action, the negative button beside a dismissive '
        'secondary one and no primary. Add a secondary button beside a '
        'primary one only for a real alternative.',
  ],
  donts: [
    'Use it for a hint that closes on its own; that takes a tooltip.',
    'Use it for a long task that scrolls or must block the page; that takes '
        'a modal.',
    'Expect it to open or close itself: the buttons run their callbacks and '
        'nothing more.',
  ],
  accessibility: [
    'Each button reads as a button named by its label, and the link reads as '
        'a link; all take a Tab stop in reading order.',
    'The popover holds no tap target of its own: each button keeps the hit '
        'size of its button.',
    'The text wraps at a larger text scale, and the popover grows with it.',
    'The popover draws no color-only meaning: its presence alone shows open '
        'and closed.',
    'The light description reads 3.95:1, under the 4.5:1 text floor; this is '
        'the Figma look.',
  ],
);

const meta = Meta(StratumPopover.new, argsType: PopoverKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Popover',
  path: CatalogFolder.popover,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
PopoverKnobsArgs _knobs() => PopoverKnobsArgs(
  title: presetKnob('title', popoverTitlePresets),
  description: presetKnob('description', popoverDescriptionPresets),
  image: presetKnob('image', popoverImagePresets),
  link: presetKnob('link', popoverLinkPresets),
  primaryLabel: presetKnob('primaryLabel', popoverPrimaryPresets),
  secondaryLabel: presetKnob('secondaryLabel', popoverSecondaryPresets),
  tertiaryLabel: presetKnob('tertiaryLabel', popoverTertiaryPresets),
  negativeLabel: presetKnob('negativeLabel', popoverNegativePresets),
  customWidth: presetKnob('customWidth', popoverCustomWidthPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PopoverKnobsArgs _fixedKnobs() => PopoverKnobsArgs.fixed(
  title: popoverTitlePresets.first,
  description: popoverDescriptionPresets.first,
  image: popoverImagePresets.first,
  link: popoverLinkPresets.first,
  primaryLabel: popoverPrimaryPresets.first,
  secondaryLabel: popoverSecondaryPresets.first,
  tertiaryLabel: popoverTertiaryPresets.first,
  negativeLabel: popoverNegativePresets.first,
  customWidth: popoverCustomWidthPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPopover _frameChild(BuildContext context, PopoverKnobsArgs args) =>
    StratumPopover(title: PopoverTexts.title.of(context));

void _noop() {}

/// The 48 px slot the Figma popover draws, with no padding of its own.
const _contentSlot = StratumSlot(
  name: 'content',
  height: 48,
  padding: EdgeInsets.zero,
);

/// The popover with the parts the arguments name; `null` leaves a part out.
///
/// The press callbacks default to none: the Variants and Accessibility stories
/// have no callback report.
Widget _popover(
  BuildContext context, {
  SampleText? title = PopoverTexts.title,
  SampleText? description = PopoverTexts.description,
  Widget? image,
  bool link = false,
  bool content = false,
  SampleText? primary,
  SampleText? secondary,
  SampleText? tertiary,
  SampleText? negative,
  bool reverse = false,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  StratumPopoverType type = StratumPopoverType.full,
  VoidCallback onLink = _noop,
  VoidCallback onPrimary = _noop,
  VoidCallback onSecondary = _noop,
  VoidCallback onTertiary = _noop,
  VoidCallback onNegative = _noop,
}) => StratumPopover(
  title: title?.of(context),
  description: description?.of(context),
  image: image,
  link: link ? samplePopoverLink(context, PopoverTexts.link, onLink) : null,
  content: content ? _contentSlot : null,
  primaryLabel: primary?.of(context),
  secondaryLabel: secondary?.of(context),
  tertiaryLabel: tertiary?.of(context),
  negativeLabel: negative?.of(context),
  reverse: reverse,
  tailSide: tailSide,
  tailOffset: tailOffset,
  type: type,
  onPrimaryPressed: onPrimary,
  onSecondaryPressed: onSecondary,
  onTertiaryPressed: onTertiary,
  onNegativePressed: onNegative,
);

/// The tail positions the Figma set draws: each side at its start, middle,
/// and end.
const _tailOffsets = [(0.15, 'start'), (0.5, 'middle'), (0.85, 'end')];

/// Each type, then the parts one by one on the full look, then each side's
/// three tail positions.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'Type',
        cells: [
          for (final type in StratumPopoverType.values)
            VariantCell(
              caption: type.name,
              child: _popover(
                context,
                link: true,
                content: true,
                primary: PopoverTexts.primary,
                type: type,
              ),
            ),
        ],
      ),
      VariantSection(
        title: 'Parts',
        cells: [
          VariantCell(caption: 'text only', child: _popover(context)),
          VariantCell(
            caption: 'image',
            child: _popover(context, image: samplePopoverImage(context)),
          ),
          VariantCell(caption: 'link', child: _popover(context, link: true)),
          VariantCell(
            caption: 'content',
            child: _popover(context, content: true),
          ),
          VariantCell(
            caption: 'one button',
            child: _popover(context, primary: PopoverTexts.primary),
          ),
          VariantCell(
            caption: 'three buttons',
            child: _popover(
              context,
              primary: PopoverTexts.primary,
              secondary: PopoverTexts.secondary,
              tertiary: PopoverTexts.tertiary,
            ),
          ),
          VariantCell(
            caption: 'negative and secondary',
            child: _popover(
              context,
              negative: PopoverTexts.negative,
              secondary: PopoverTexts.secondary,
            ),
          ),
          VariantCell(
            caption: 'avatar group image',
            child: _popover(context, image: samplePopoverAvatarGroup(context)),
          ),
          VariantCell(
            caption: 'no title',
            child: _popover(context, title: null),
          ),
        ],
      ),
      VariantSection(
        title: 'Button order',
        cells: [
          for (final reverse in [false, true])
            VariantCell(
              caption: reverse ? 'reverse' : 'default',
              child: _popover(
                context,
                negative: PopoverTexts.negative,
                tertiary: PopoverTexts.tertiary,
                secondary: PopoverTexts.secondary,
                primary: PopoverTexts.primary,
                reverse: reverse,
              ),
            ),
        ],
      ),
      for (final side in StratumOverlaySide.values)
        VariantSection(
          title: 'Tail on ${side.name}',
          cells: [
            for (final (offset, caption) in _tailOffsets)
              VariantCell(
                caption: caption,
                child: _popover(context, tailSide: side, tailOffset: offset),
              ),
          ],
        ),
    ],
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumPopover(
    title: args.title.build(context),
    description: args.description.build(context),
    image: args.image.build(context),
    link: args.link.build(context),
    content: args.content == SlotPreset.slot
        ? _contentSlot
        : slotFor(context, args.content, name: 'content'),
    primaryLabel: args.primaryLabel.build(context),
    secondaryLabel: args.secondaryLabel.build(context),
    tertiaryLabel: args.tertiaryLabel.build(context),
    negativeLabel: args.negativeLabel.build(context),
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    type: args.type,
    primaryClosesPopover: args.primaryClosesPopover,
    secondaryClosesPopover: args.secondaryClosesPopover,
    tertiaryClosesPopover: args.tertiaryClosesPopover,
    negativeClosesPopover: args.negativeClosesPopover,
    reverse: args.reverse,
    customWidth: args.customWidth.build(context),
    themeMode: args.themeMode,
    onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
    onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
    onTertiaryPressed: reportCallback(context, 'onTertiaryPressed'),
    onNegativePressed: reportCallback(context, 'onNegativePressed'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _popover(
      context,
      description: null,
      link: true,
      primary: PopoverTexts.primary,
    ),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _surveyQuestion = SampleText(
  th: 'กระบวนการสมัครง่ายหรือยากสำหรับคุณแค่ไหน?',
  en: 'How easy or difficult was the application process for you?',
);
const _difficultLabel = SampleText(th: 'ยาก', en: 'Difficult');
const _neutralLabel = SampleText(th: 'เฉย ๆ', en: 'Neutral');
const _easyLabel = SampleText(th: 'ง่าย', en: 'Easy');
const _submitLabel = SampleText(th: 'ส่ง', en: 'Submit');
const _skipLabel = SampleText(th: 'ข้าม', en: 'Skip');

const _deleteTitle = SampleText(
  th: 'ลบกิ่งตัวกรองนี้?',
  en: 'Delete filter branch?',
);
const _deleteDescription = SampleText(
  th: 'การลบกิ่งนี้จะลบตัวกรองที่คุณเพิ่มไว้ในกิ่งด้วย',
  en: "Deleting this branch will also delete the filters you've added to it.",
);
const _deleteLabel = SampleText(th: 'ลบ', en: 'Delete');
const _cancelLabel = SampleText(th: 'ยกเลิก', en: 'Cancel');

const _nightsTitle = SampleText(th: 'กี่คืน?', en: 'How many nights?');
const _nightsDescription = SampleText(
  th: 'โดยเฉลี่ยมีการจอง 22 คืน หากว่างตลอดทั้งเดือน',
  en: '22 nights booked on average if available all month',
);
const _saveLabel = SampleText(th: 'บันทึก', en: 'Save');

const _resourcesTitle = SampleText(
  th: 'ต้องการแหล่งข้อมูล?',
  en: 'Need resources?',
);
const _resourcesDescription = SampleText(
  th: 'เว็บบินาร์ คู่มือ และชุมชนที่คึกคัก ช่วยให้คุณใช้ Stratum ได้คุ้มค่าที่สุด',
  en:
      'Webinars, guides, and an active community to help you get the most '
      'out of Stratum',
);
const _exploreLabel = SampleText(th: 'สำรวจ', en: 'Explore');
const _notNowLabel = SampleText(th: 'ไว้ก่อน', en: 'Not now');

/// The three people of the `Need resources` avatar group, each with a
/// picture.
const _resourcePeople = [
  (SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper'), samplePicturePath),
  (SampleText(th: 'วิภา รัตนากร', en: 'Leslie Alexander'), sampleSunsetPath),
  (SampleText(th: 'ธนา สุขสวัสดิ์', en: 'Kristin Watson'), sampleOceanPath),
];

/// The width the Figma popover examples draw, except `Need resources`.
const _exampleWidth = 320.0;

/// The width the Figma `Need resources` example draws.
const _resourcesWidth = 300.0;

/// The ease survey radio group; it holds its own pick, `Neutral` first.
class _SurveyBody extends StatefulWidget {
  const _SurveyBody();

  @override
  State<_SurveyBody> createState() => _SurveyBodyState();
}

class _SurveyBodyState extends State<_SurveyBody> {
  int _picked = 1;

  @override
  Widget build(BuildContext context) {
    final space = context.theme.space;
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.fromLTRB(space.md, space.sm, space.md, 0),
      ),
      child: StratumRadioGroup<int>(
        groupValue: _picked,
        groupLabel: _surveyQuestion.of(context),
        style: StratumFieldStyle.outline,
        size: WidgetSize.large,
        onChanged: (value) => setState(() => _picked = value ?? _picked),
        children: [
          StratumLeftRadio<int>(value: 0, label: _difficultLabel.of(context)),
          StratumLeftRadio<int>(value: 1, label: _neutralLabel.of(context)),
          StratumLeftRadio<int>(value: 2, label: _easyLabel.of(context)),
        ],
      ),
    );
  }
}

/// The nights stepper; it holds its own count, 7 first.
class _NightsBody extends StatefulWidget {
  const _NightsBody();

  @override
  State<_NightsBody> createState() => _NightsBodyState();
}

class _NightsBodyState extends State<_NightsBody> {
  num _nights = 7;

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(
      padding: EdgeInsets.symmetric(horizontal: context.theme.space.md),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => StratumStepper(
        value: _nights,
        min: 1,
        style: StratumFieldStyle.shaded,
        size: WidgetSize.large,
        customWidth: constraints.maxWidth,
        onChanged: (value) => setState(() => _nights = value),
      ),
    ),
  );
}

/// The four Figma examples, in Figma order.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Ease survey',
    build: (context) => StratumPopover(
      content: const _SurveyBody(),
      primaryLabel: _submitLabel.of(context),
      secondaryLabel: _skipLabel.of(context),
      reverse: true,
      tailSide: StratumOverlaySide.start,
      customWidth: _exampleWidth,
      onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
      onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
    ),
  ),
  (
    caption: 'Delete filter branch',
    build: (context) => StratumPopover(
      title: _deleteTitle.of(context),
      description: _deleteDescription.of(context),
      negativeLabel: _deleteLabel.of(context),
      secondaryLabel: _cancelLabel.of(context),
      tailSide: StratumOverlaySide.bottom,
      customWidth: _exampleWidth,
      onNegativePressed: reportCallback(context, 'onNegativePressed'),
      onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
    ),
  ),
  (
    caption: 'Nights picker',
    build: (context) => StratumPopover(
      title: _nightsTitle.of(context),
      description: _nightsDescription.of(context),
      content: const _NightsBody(),
      primaryLabel: _saveLabel.of(context),
      secondaryLabel: _cancelLabel.of(context),
      reverse: true,
      tailSide: StratumOverlaySide.end,
      tailOffset: 0.15,
      customWidth: _exampleWidth,
      onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
      onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
    ),
  ),
  (
    caption: 'Need resources',
    build: (context) => StratumPopover(
      title: _resourcesTitle.of(context),
      description: _resourcesDescription.of(context),
      image: StratumAvatarGroup(
        members: [
          for (final (name, picture) in _resourcePeople)
            StratumAvatarGroupMember(
              name: name.of(context),
              image: AssetImage(picture),
            ),
        ],
        size: WidgetSize.large,
      ),
      primaryLabel: _exploreLabel.of(context),
      secondaryLabel: _notNowLabel.of(context),
      reverse: true,
      tailSide: StratumOverlaySide.top,
      tailOffset: 0.15,
      customWidth: _resourcesWidth,
      onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
      onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
