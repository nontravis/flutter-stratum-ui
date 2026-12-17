import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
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
import 'rich_tooltip_knobs.dart';

part 'rich_tooltip.stories.g.dart';
part 'rich_tooltip.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumRichTooltip(
  title: 'Share a view',
  description: 'Send a read-only link.',
  primaryActionLabel: 'Copy link',
  tailSide: StratumOverlaySide.bottom,
  onPrimaryPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55581-31099',
  ),
  usage: _$usage,
  dos: [
    'Use it to introduce a feature that needs a sentence of context and a '
        'call to action.',
    'Write the title in one short phrase under about 50 characters, in '
        'sentence case, and the body in one or two plain sentences.',
    'Give each action a verb label, and at most two actions.',
  ],
  donts: [
    'Use it when one short phrase is enough; that takes the simple tooltip.',
    'Use it when the user works in the panel; that takes the popover.',
    'Put an important action behind a long-press: touch users find it hard.',
  ],
  accessibility: [
    'With no action, the bubble is hidden from the screen reader: its text '
        'names or describes the trigger, which carries the label.',
    'With actions, each action reads as a button named by its label and takes '
        'a Tab stop in reading order.',
    'The bubble holds no tap target of its own: each action keeps the hit '
        'size of its button.',
    'The text wraps at a larger text scale, and the bubble grows with it.',
    'The bubble draws no color-only meaning: its presence alone shows open '
        'and closed.',
  ],
);

const meta = Meta(StratumRichTooltip.new, argsType: RichTooltipKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Rich tooltip',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
RichTooltipKnobsArgs _knobs() => RichTooltipKnobsArgs(
  title: presetKnob('title', richTooltipTitlePresets),
  description: presetKnob('description', richTooltipDescriptionPresets),
  image: presetKnob('image', richTooltipImagePresets),
  shortcut: presetKnob('shortcut', richTooltipShortcutPresets),
  primaryActionLabel: presetKnob(
    'primaryActionLabel',
    richTooltipPrimaryActionPresets,
  ),
  secondaryActionLabel: presetKnob(
    'secondaryActionLabel',
    richTooltipSecondaryActionPresets,
  ),
  customWidth: presetKnob('customWidth', richTooltipCustomWidthPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RichTooltipKnobsArgs _fixedKnobs() => RichTooltipKnobsArgs.fixed(
  title: richTooltipTitlePresets.first,
  description: richTooltipDescriptionPresets.first,
  image: richTooltipImagePresets.first,
  shortcut: richTooltipShortcutPresets.first,
  primaryActionLabel: richTooltipPrimaryActionPresets.first,
  secondaryActionLabel: richTooltipSecondaryActionPresets.first,
  customWidth: richTooltipCustomWidthPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRichTooltip _frameChild(
  BuildContext context,
  RichTooltipKnobsArgs args,
) => StratumRichTooltip(title: RichTooltipTexts.title.of(context));

void _noop() {}

/// The bubble with the parts the arguments name; `null` leaves a part out.
///
/// [onPress] runs each action; the Variants and Accessibility stories pass
/// none, since they have no callback report.
Widget _bubble(
  BuildContext context, {
  SampleText? title = RichTooltipTexts.title,
  SampleText? description = RichTooltipTexts.description,
  bool image = false,
  StratumKeyboardShortcut? shortcut,
  SampleText? primary,
  SampleText? secondary,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  double? width,
  VoidCallback onPress = _noop,
}) => inRichTooltipShortcutScope(
  StratumRichTooltip(
    title: title?.of(context),
    description: description?.of(context),
    image: image ? sampleRichTooltipImage(context) : null,
    shortcut: shortcut,
    primaryActionLabel: primary?.of(context),
    secondaryActionLabel: secondary?.of(context),
    tailSide: tailSide,
    tailOffset: tailOffset,
    customWidth: width,
    onPrimaryPressed: onPress,
    onSecondaryPressed: onPress,
  ),
);

/// The tail positions the Figma set draws: each side at its start, middle,
/// and end, and the bubble with no tail.
const _tailOffsets = [(0.15, 'start'), (0.5, 'middle'), (0.85, 'end')];

/// The bubble's parts one by one, then each side's three tail positions.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'Parts',
        cells: [
          VariantCell(caption: 'text only', child: _bubble(context)),
          VariantCell(caption: 'image', child: _bubble(context, image: true)),
          VariantCell(
            caption: 'shortcut',
            child: _bubble(context, shortcut: richTooltipShareShortcut),
          ),
          VariantCell(
            caption: 'one action',
            child: _bubble(context, primary: RichTooltipTexts.primaryAction),
          ),
          VariantCell(
            caption: 'two actions',
            child: _bubble(
              context,
              primary: RichTooltipTexts.primaryAction,
              secondary: RichTooltipTexts.secondaryAction,
            ),
          ),
          VariantCell(
            caption: 'no title',
            child: _bubble(context, title: null),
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
                child: _bubble(context, tailSide: side, tailOffset: offset),
              ),
          ],
        ),
    ],
  ),
);

/// [playgroundSetup] with every shortcut preset declared in a scope around the
/// bubble.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(context, inRichTooltipShortcutScope(child), args);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumRichTooltip(
    title: args.title.build(context),
    description: args.description.build(context),
    image: args.image.build(context),
    shortcut: args.shortcut.build(context),
    primaryActionLabel: args.primaryActionLabel.build(context),
    secondaryActionLabel: args.secondaryActionLabel.build(context),
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    customWidth: args.customWidth.build(context),
    themeMode: args.themeMode,
    onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
    onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

/// Wide enough that the text-scale scene's doubled text fits the stage's
/// height.
const _accessibilityWidth = 260.0;

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _bubble(
      context,
      primary: RichTooltipTexts.primaryAction,
      secondary: RichTooltipTexts.secondaryAction,
      tailSide: StratumOverlaySide.bottom,
      width: _accessibilityWidth,
    ),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _sharingScenario = 'Sharing - a new feature with one action';
const _filtersScenario = 'Data table - a feature with an image and two actions';
const _autosaveScenario = 'Editor - a title and a body only';
const _commandScenario = 'Command bar - a body with a shortcut';
const _reorderScenario = 'Board - a tooltip with no pointer';

const _sharingTrigger = SampleText(th: 'ปุ่มแชร์', en: 'Share button');
const _filtersTrigger = SampleText(th: 'ปุ่มตัวกรอง', en: 'Filters button');
const _autosaveTrigger = SampleText(th: 'สถานะเอกสาร', en: 'Document status');
const _commandTrigger = SampleText(th: 'ปุ่มค้นหา', en: 'Search button');
const _reorderTrigger = SampleText(th: 'การ์ดงาน', en: 'Task card');

const _filtersTitle = SampleText(th: 'ตัวกรอง', en: 'Filters');
const _filtersBody = SampleText(
  th: 'บันทึกตัวกรองไว้ใช้ซ้ำ',
  en: 'Save a filter.',
);
const _filtersSave = SampleText(th: 'บันทึกตัวกรอง', en: 'Save filter');
const _filtersSkip = SampleText(th: 'ข้ามไปก่อน', en: 'Skip for now');
const _autosaveTitle = SampleText(
  th: 'เปิดบันทึกอัตโนมัติ',
  en: 'Autosave is on',
);
const _autosaveBody = SampleText(
  th: 'การเปลี่ยนแปลงจะบันทึกทันทีที่พิมพ์',
  en: 'Changes save as you type.',
);
const _commandBody = SampleText(
  th: 'เปิดแถบคำสั่ง',
  en: 'Open the command bar.',
);
const _reorderTitle = SampleText(th: 'เคล็ดลับ', en: 'Tip');
const _reorderBody = SampleText(
  th: 'ลากเพื่อจัดลำดับใหม่',
  en: 'Drag to reorder.',
);

/// The [trigger] text with the [bubble] under it, as an anchored overlay
/// places it.
Widget _stage(
  BuildContext context, {
  required SampleText trigger,
  required Widget bubble,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  gap: context.theme.space.xs2,
  children: [Text(trigger.of(context)), bubble],
);

Widget _sharingScene(BuildContext context) => _stage(
  context,
  trigger: _sharingTrigger,
  bubble: _bubble(
    context,
    primary: RichTooltipTexts.primaryAction,
    tailSide: StratumOverlaySide.top,
    tailOffset: 0.15,
    onPress: reportCallback(context, 'onPrimaryPressed'),
  ),
);

Widget _filtersScene(BuildContext context) => _stage(
  context,
  trigger: _filtersTrigger,
  bubble: _bubble(
    context,
    title: _filtersTitle,
    description: _filtersBody,
    image: true,
    primary: _filtersSave,
    secondary: _filtersSkip,
    tailSide: StratumOverlaySide.top,
    tailOffset: 0.15,
    onPress: reportCallback(context, 'onPrimaryPressed'),
  ),
);

Widget _autosaveScene(BuildContext context) => _stage(
  context,
  trigger: _autosaveTrigger,
  bubble: _bubble(
    context,
    title: _autosaveTitle,
    description: _autosaveBody,
    tailSide: StratumOverlaySide.top,
    tailOffset: 0.15,
  ),
);

Widget _commandScene(BuildContext context) => _stage(
  context,
  trigger: _commandTrigger,
  bubble: _bubble(
    context,
    title: null,
    description: _commandBody,
    shortcut: richTooltipShareShortcut,
    tailSide: StratumOverlaySide.top,
    tailOffset: 0.15,
  ),
);

Widget _reorderScene(BuildContext context) => _stage(
  context,
  trigger: _reorderTrigger,
  bubble: _bubble(context, title: _reorderTitle, description: _reorderBody),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _sharingScenario, scene: _sharingScene),
    ExampleScenario(name: _filtersScenario, scene: _filtersScene),
    ExampleScenario(name: _autosaveScenario, scene: _autosaveScene),
    ExampleScenario(name: _commandScenario, scene: _commandScene),
    ExampleScenario(name: _reorderScenario, scene: _reorderScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
