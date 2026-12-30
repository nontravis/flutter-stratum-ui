import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'base_popover_knobs.dart';

part 'base_popover.stories.g.dart';
part 'base_popover.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumBasePopover(
  tailSide: StratumOverlaySide.bottom,
  child: ContainerLayout(
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    child: const Text('Your content'),
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=1283-24236',
  ),
  usage: _$usage,
  dos: [
    'Use it as the shell of a new popover-family surface that needs the '
        'bubble and its pointing tail around its own content.',
    'Pass the side and offset an anchored overlay reports, so the tail keeps '
        'pointing at the trigger.',
    'Give the content its own padding: the shell adds none.',
  ],
  donts: [
    'Use it to show content to users on its own; that takes the popover.',
    'Expect it to place itself: it draws the side and offset it is given.',
  ],
  accessibility: [
    'The shell is decorative: it adds no role, label, or focus stop, and the '
        'content reads and focuses as it does without it.',
    'The shell grows with its content at a larger text scale.',
  ],
);

const meta = Meta(StratumBasePopover.new, argsType: BasePopoverKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Base popover',
  path: CatalogFolder.popover,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
BasePopoverKnobsArgs _knobs() => BasePopoverKnobsArgs(
  child: requiredPresetKnob('child', basePopoverChildPresets),
  customWidth: presetKnob('customWidth', basePopoverCustomWidthPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BasePopoverKnobsArgs _fixedKnobs() => BasePopoverKnobsArgs.fixed(
  child: basePopoverChildPresets.first,
  customWidth: basePopoverCustomWidthPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBasePopover _frameChild(
  BuildContext context,
  BasePopoverKnobsArgs args,
) => StratumBasePopover(child: basePopoverChildPresets.first.valueOf(context));

/// The shell around a short text, with the tail the arguments name.
Widget _shell(
  BuildContext context, {
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
}) => StratumBasePopover(
  tailSide: tailSide,
  tailOffset: tailOffset,
  child: basePopoverChildPresets.first.valueOf(context),
);

/// The tail positions the Figma set draws: each side at its start, middle,
/// and end, and the shell with no tail.
const _tailOffsets = [(0.15, 'start'), (0.5, 'middle'), (0.85, 'end')];

/// The shell with no tail, then each side's three tail positions.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'No tail',
        cells: [VariantCell(caption: 'none', child: _shell(context))],
      ),
      for (final side in StratumOverlaySide.values)
        VariantSection(
          title: 'Tail on ${side.name}',
          cells: [
            for (final (offset, caption) in _tailOffsets)
              VariantCell(
                caption: caption,
                child: _shell(context, tailSide: side, tailOffset: offset),
              ),
          ],
        ),
    ],
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumBasePopover(
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    customWidth: args.customWidth.build(context),
    themeMode: args.themeMode,
    child: args.child.valueOf(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _shell(context, tailSide: StratumOverlaySide.bottom),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bookingScenario = 'Booking - pick a date range';
const _messageScenario = 'Messaging - reactions under a message';
const _searchScenario = 'Shopping - suggestions under the search field';

const _bookingTitle = SampleText(th: 'เลือกวันเข้าพัก', en: 'Choose your stay');
const _bookingDates = SampleText(th: '12 - 15 ธันวาคม', en: '12 - 15 December');
const _messageText = SampleText(
  th: 'เจอกันที่ร้านกาแฟตอนบ่ายสอง',
  en: 'See you at the cafe at two',
);
const _reactions = SampleText(th: 'ถูกใจ 3 คน', en: '3 people liked this');
const _suggestions = [
  SampleText(th: 'หูฟังไร้สาย', en: 'Wireless earbuds'),
  SampleText(th: 'หูฟังครอบหู', en: 'Over-ear headphones'),
  SampleText(th: 'หูฟังออกกำลังกาย', en: 'Sport earphones'),
];

/// [content] as the lines of a shell's body.
Widget _lines(BuildContext context, List<SampleText> content) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  gap: context.theme.space.sm,
  children: [for (final line in content) Text(line.of(context))],
);

Widget _bookingScene(BuildContext context) => _stage(
  context,
  trigger: _bookingDates,
  shell: StratumBasePopover(
    tailSide: StratumOverlaySide.top,
    tailOffset: 0.2,
    child: _lines(context, const [_bookingTitle, _bookingDates]),
  ),
);

Widget _messageScene(BuildContext context) => _stage(
  context,
  trigger: _messageText,
  shell: StratumBasePopover(
    tailSide: StratumOverlaySide.bottom,
    tailOffset: 0.8,
    child: _lines(context, const [_reactions]),
  ),
  shellFirst: true,
);

Widget _searchScene(BuildContext context) => _stage(
  context,
  trigger: _suggestions.first,
  shell: StratumBasePopover(child: _lines(context, _suggestions)),
);

/// The [trigger] text with the [shell] under it, or above it with
/// [shellFirst], as an anchored overlay places it.
Widget _stage(
  BuildContext context, {
  required SampleText trigger,
  required Widget shell,
  bool shellFirst = false,
}) {
  final gap = context.theme.space.sm;
  final label = Text(trigger.of(context));
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    gap: gap,
    children: shellFirst ? [shell, label] : [label, shell],
  );
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _bookingScenario, scene: _bookingScene),
    ExampleScenario(name: _messageScenario, scene: _messageScene),
    ExampleScenario(name: _searchScenario, scene: _searchScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
