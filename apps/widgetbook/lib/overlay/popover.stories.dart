import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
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
    'Give it one primary button, and add a secondary one only for a real '
        'alternative.',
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

const _filtersScenario = 'Shopping - a filter panel with two actions';
const _rolesScenario = 'Team settings - a short explanation with a link';
const _coverScenario = 'Blog editor - a quick task with an image';
const _slotScenario = 'Dashboard - a panel with slot content only';
const _confirmScenario = 'Documents - a confirm with three choices';

const _filtersTrigger = SampleText(th: 'ปุ่มตัวกรอง', en: 'Filters button');
const _rolesTrigger = SampleText(th: 'ปุ่มบทบาท', en: 'Roles button');
const _coverTrigger = SampleText(th: 'ปุ่มภาพปก', en: 'Cover button');
const _slotTrigger = SampleText(th: 'ปุ่มเพิ่มวิดเจ็ต', en: 'Widget button');
const _confirmTrigger = SampleText(th: 'ปุ่มปิดเอกสาร', en: 'Close document');

const _rolesTitle = SampleText(th: 'เกี่ยวกับบทบาท', en: 'About roles');
const _rolesBody = SampleText(
  th: 'บทบาทกำหนดว่าสมาชิกแก้ไขอะไรได้บ้าง',
  en: 'A role sets what a member can edit.',
);
const _coverTitle = SampleText(th: 'เพิ่มภาพปก', en: 'Add a cover');
const _coverBody = SampleText(
  th: 'เลือกภาพที่แสดงเหนือบทความ',
  en: 'Pick the picture shown above the post.',
);
const _coverPrimary = SampleText(th: 'เพิ่มภาพ', en: 'Add');
const _confirmTitle = SampleText(
  th: 'บันทึกการเปลี่ยนแปลง?',
  en: 'Save changes?',
);
const _confirmBody = SampleText(
  th: 'เอกสารนี้มีการแก้ไขที่ยังไม่ได้บันทึก',
  en: 'This document has edits you have not saved.',
);
const _confirmPrimary = SampleText(th: 'บันทึก', en: 'Save');
const _confirmSecondary = SampleText(th: 'ไม่บันทึก', en: 'Do not save');

/// The [trigger] text with the [popover] under it, as an anchored overlay
/// places it.
Widget _stage(
  BuildContext context, {
  required SampleText trigger,
  required Widget popover,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  gap: context.theme.space.xs2,
  children: [Text(trigger.of(context)), popover],
);

Widget _filtersScene(BuildContext context) => _stage(
  context,
  trigger: _filtersTrigger,
  popover: _popover(
    context,
    primary: PopoverTexts.primary,
    secondary: PopoverTexts.secondary,
    onPrimary: reportCallback(context, 'onPrimaryPressed'),
    onSecondary: reportCallback(context, 'onSecondaryPressed'),
  ),
);

Widget _rolesScene(BuildContext context) => _stage(
  context,
  trigger: _rolesTrigger,
  popover: _popover(
    context,
    title: _rolesTitle,
    description: _rolesBody,
    link: true,
    onLink: reportCallback(context, 'link onPressed'),
  ),
);

Widget _coverScene(BuildContext context) => _stage(
  context,
  trigger: _coverTrigger,
  popover: _popover(
    context,
    title: _coverTitle,
    description: _coverBody,
    image: samplePopoverImage(context),
    primary: _coverPrimary,
    onPrimary: reportCallback(context, 'onPrimaryPressed'),
  ),
);

Widget _slotScene(BuildContext context) => _stage(
  context,
  trigger: _slotTrigger,
  popover: _popover(
    context,
    title: null,
    description: null,
    content: true,
    type: StratumPopoverType.compact,
  ),
);

Widget _confirmScene(BuildContext context) => _stage(
  context,
  trigger: _confirmTrigger,
  popover: _popover(
    context,
    title: _confirmTitle,
    description: _confirmBody,
    primary: _confirmPrimary,
    secondary: _confirmSecondary,
    tertiary: PopoverTexts.tertiary,
    onPrimary: reportCallback(context, 'onPrimaryPressed'),
    onSecondary: reportCallback(context, 'onSecondaryPressed'),
    onTertiary: reportCallback(context, 'onTertiaryPressed'),
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _filtersScenario, scene: _filtersScene),
    ExampleScenario(name: _rolesScenario, scene: _rolesScene),
    ExampleScenario(name: _coverScenario, scene: _coverScene),
    ExampleScenario(name: _slotScenario, scene: _slotScene),
    ExampleScenario(name: _confirmScenario, scene: _confirmScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
