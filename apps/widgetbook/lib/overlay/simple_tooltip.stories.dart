import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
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
import 'simple_tooltip_knobs.dart';

part 'simple_tooltip.stories.g.dart';
part 'simple_tooltip.stories.usage.g.dart';

/// The shortcut the shown usage code passes; a scope above declares it.
final _deleteShortcut = StratumKeyboardShortcut(
  id: 'delete',
  keys: const [StratumKey.primary(), StratumKey.character('D')],
  onInvoked: () {},
);

@UsageExample.show()
Widget _example(BuildContext context) => StratumShortcutScope(
  shortcuts: [_deleteShortcut],
  child: StratumSimpleTooltip(
    text: 'Delete',
    shortcut: _deleteShortcut,
    tailSide: StratumOverlaySide.bottom,
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55581-31201',
  ),
  usage: _$usage,
  dos: [
    'Use it to name an icon button or give a control a hint that fits in one '
        'phrase.',
    'Write the text in under about 60 characters, in sentence case, with no '
        'trailing period.',
    'Pass the shortcut as keys so it keeps the on-color look of the bubble.',
  ],
  donts: [
    'Use it when the hint needs a title, an image, or an action; that takes '
        'the rich tooltip.',
    'Use it when the user opens a panel to read or act in; that takes the '
        'popover.',
    'Hold information only in a tooltip: touch users reach it only by a '
        'long-press.',
  ],
  accessibility: [
    'The bubble is hidden from the screen reader: its text names or '
        'describes the trigger, which carries the label.',
    'The bubble adds no focus stop or tap target.',
    'The text wraps at a larger text scale, and the bubble grows with it.',
    'The bubble draws no color-only meaning: its presence alone shows open '
        'and closed.',
  ],
);

const meta = Meta(StratumSimpleTooltip.new, argsType: SimpleTooltipKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Simple tooltip',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SimpleTooltipKnobsArgs _knobs() => SimpleTooltipKnobsArgs(
  text: presetKnob('text', simpleTooltipTextPresets),
  shortcut: presetKnob('shortcut', simpleTooltipShortcutPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SimpleTooltipKnobsArgs _fixedKnobs() => SimpleTooltipKnobsArgs.fixed(
  text: simpleTooltipTextPresets.first,
  shortcut: simpleTooltipShortcutPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSimpleTooltip _frameChild(
  BuildContext context,
  SimpleTooltipKnobsArgs args,
) => StratumSimpleTooltip(text: SimpleTooltipTexts.name.of(context));

/// The bubble around [text], with the shortcut and the tail the arguments
/// name.
Widget _bubble(
  BuildContext context, {
  SampleText text = SimpleTooltipTexts.name,
  StratumKeyboardShortcut? shortcut,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
}) => StratumSimpleTooltip(
  text: text.of(context),
  shortcut: shortcut,
  tailSide: tailSide,
  tailOffset: tailOffset,
);

/// The tail positions the Figma set draws: each side at its start, middle,
/// and end, and the bubble with no tail.
const _tailOffsets = [(0.15, 'start'), (0.5, 'middle'), (0.85, 'end')];

/// The bubble with no tail, with a shortcut, then each side's three tail
/// positions.
Widget _variantsGrid() => Builder(
  builder: (context) => inSimpleTooltipShortcutScope(
    VariantsGrid(
      sections: [
        VariantSection(
          title: 'No tail',
          cells: [VariantCell(caption: 'none', child: _bubble(context))],
        ),
        VariantSection(
          title: 'With shortcut',
          cells: [
            VariantCell(
              caption: 'keys',
              child: _bubble(context, shortcut: simpleTooltipBoldShortcut),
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
  ),
);

/// [playgroundSetup] with every shortcut preset declared in a scope around the
/// bubble.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(context, inSimpleTooltipShortcutScope(child), args);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumSimpleTooltip(
    text: args.text.build(context),
    shortcut: args.shortcut.build(context),
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    themeMode: args.themeMode,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => inSimpleTooltipShortcutScope(
      _bubble(
        context,
        shortcut: simpleTooltipBoldShortcut,
        tailSide: StratumOverlaySide.bottom,
      ),
    ),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _deleteScenario = 'Editor - an icon button names its action';
const _boldScenario = 'Documents - a toolbar button shows its keys';
const _menuScenario = 'Dashboard - a hint on a trigger at its right';
const _savedScenario = 'Notes - a bubble with no pointer';

const _trashButton = SampleText(th: 'ปุ่มถังขยะ', en: 'Trash button');
const _boldButton = SampleText(th: 'ปุ่มตัวหนา', en: 'Bold button');
const _menuButton = SampleText(th: 'ปุ่มเมนู', en: 'Menu button');
const _noteTitle = SampleText(th: 'บันทึกประจำวัน', en: 'Daily note');
const _bold = SampleText(th: 'ตัวหนา', en: 'Bold');
const _saved = SampleText(th: 'บันทึกแล้ว', en: 'Saved');

/// The [trigger] text with the [bubble] beside it on [axis], the bubble first
/// with [bubbleFirst], as an anchored overlay places it.
Widget _stage(
  BuildContext context, {
  required SampleText trigger,
  required Widget bubble,
  Axis axis = Axis.vertical,
  bool bubbleFirst = false,
}) {
  final padding = EdgeInsets.all(context.theme.space.md);
  final gap = context.theme.space.xs2;
  final label = Text(trigger.of(context));
  final children = bubbleFirst ? [bubble, label] : [label, bubble];
  return inSimpleTooltipShortcutScope(switch (axis) {
    Axis.vertical => ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      style: WidgetStyle(padding: padding),
      gap: gap,
      children: children,
    ),
    Axis.horizontal => RowLayout(
      mainAxisSize: MainAxisSize.min,
      style: WidgetStyle(padding: padding),
      gap: gap,
      children: [for (final child in children) Flexible(child: child)],
    ),
  });
}

Widget _deleteScene(BuildContext context) => _stage(
  context,
  trigger: _trashButton,
  bubble: _bubble(
    context,
    tailSide: StratumOverlaySide.bottom,
    tailOffset: 0.85,
  ),
  bubbleFirst: true,
);

Widget _boldScene(BuildContext context) => _stage(
  context,
  trigger: _boldButton,
  bubble: _bubble(
    context,
    text: _bold,
    shortcut: simpleTooltipBoldShortcut,
    tailSide: StratumOverlaySide.top,
    tailOffset: 0.15,
  ),
);

Widget _menuScene(BuildContext context) => _stage(
  context,
  trigger: _menuButton,
  bubble: _bubble(
    context,
    text: SimpleTooltipTexts.hint,
    tailSide: StratumOverlaySide.end,
  ),
  axis: Axis.horizontal,
  bubbleFirst: true,
);

Widget _savedScene(BuildContext context) => _stage(
  context,
  trigger: _noteTitle,
  bubble: _bubble(context, text: _saved),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _deleteScenario, scene: _deleteScene),
    ExampleScenario(name: _boldScenario, scene: _boldScene),
    ExampleScenario(name: _menuScenario, scene: _menuScene),
    ExampleScenario(name: _savedScenario, scene: _savedScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
