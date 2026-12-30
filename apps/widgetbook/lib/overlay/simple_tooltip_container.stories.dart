import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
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
import 'simple_tooltip_container_knobs.dart';
import 'simple_tooltip_knobs.dart'
    show
        inSimpleTooltipShortcutScope,
        simpleTooltipBoldShortcut,
        simpleTooltipShortcutPresets,
        simpleTooltipShortcuts;

part 'simple_tooltip_container.stories.g.dart';
part 'simple_tooltip_container.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumSimpleTooltipContainer(
  triggerLabel: 'Delete',
  text: 'Delete this note for good',
  side: StratumOverlaySide.bottom,
  child: StratumButton(
    label: 'Delete',
    leadingIcon: PhosphorIconsRegular.trash,
    onPressed: () {},
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000335-27924',
  ),
  usage: _$usage,
  dos: [
    'Use it to give a control a hint that fits in one phrase; an icon-only '
        'button already shows its own name as a tooltip.',
    'Pass the control\'s name as the trigger label: a screen reader reads it '
        'once, and a different hint reads as its description.',
    'Pick the side with room to spare: the bubble flips when it does not '
        'fit.',
  ],
  donts: [
    'Use it when the hint needs a title, an image, or an action; that takes '
        'the rich tooltip.',
    'Use it when the user opens a panel to work in; that takes the popover.',
    'Use it for a field\'s error: an error stays on screen beside its field.',
    'Hold information only in a tooltip: touch users reach it only by a '
        'long-press.',
  ],
  accessibility: [
    'The trigger label names the control; the hint reads as its description '
        'unless it is the same words.',
    'The tooltip opens on keyboard focus at once, and Escape closes it '
        'without moving focus.',
    'The container adds no Tab stop and no tap target: the control keeps '
        'its own.',
    'A disabled control still shows its tooltip.',
  ],
);

const meta = Meta(
  StratumSimpleTooltipContainer.new,
  argsType: SimpleTooltipContainerKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Simple tooltip container',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SimpleTooltipContainerKnobsArgs _knobs() => SimpleTooltipContainerKnobsArgs(
  child: requiredPresetKnob('child', simpleTooltipContainerChildPresets),
  triggerLabel: requiredPresetKnob(
    'triggerLabel',
    simpleTooltipContainerTriggerLabelPresets,
  ),
  text: presetKnob('text', simpleTooltipContainerTextPresets),
  shortcut: presetKnob('shortcut', simpleTooltipShortcutPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SimpleTooltipContainerKnobsArgs _fixedKnobs() =>
    SimpleTooltipContainerKnobsArgs.fixed(
      child: simpleTooltipContainerChildPresets.first,
      triggerLabel: simpleTooltipContainerTriggerLabelPresets.first,
      text: simpleTooltipContainerTextPresets.first,
      shortcut: simpleTooltipShortcutPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSimpleTooltipContainer _frameChild(
  BuildContext context,
  SimpleTooltipContainerKnobsArgs args,
) => _container(context);

/// A button with a leading icon wrapped by the container, with the text and side the
/// arguments name.
StratumSimpleTooltipContainer _container(
  BuildContext context, {
  SampleText? text = SimpleTooltipContainerTexts.name,
  StratumKeyboardShortcut? shortcut,
  StratumOverlaySide side = StratumOverlaySide.top,
  IconData icon = PhosphorIconsRegular.trash,
  SampleText name = SimpleTooltipContainerTexts.name,
}) => StratumSimpleTooltipContainer(
  triggerLabel: name.of(context),
  text: text?.of(context),
  shortcut: shortcut,
  side: side,
  child: StratumButton(
    label: name.of(context),
    leadingIcon: icon,
    onPressed: _noop,
  ),
);

void _noop() {}

/// The four sides, then the hint with a shortcut and the empty hint; open one
/// at a time by hovering, focusing, or long-pressing it.
Widget _variantsGrid() => Builder(
  builder: (context) => inSimpleTooltipShortcutScope(
    VariantsGrid(
      sections: [
        VariantSection(
          title: 'Side',
          cells: [
            for (final side in StratumOverlaySide.values)
              VariantCell(
                caption: side.name,
                child: _container(context, side: side),
              ),
          ],
        ),
        VariantSection(
          title: 'Hint',
          cells: [
            VariantCell(
              caption: 'with shortcut',
              child: _container(context, shortcut: simpleTooltipBoldShortcut),
            ),
            VariantCell(
              caption: 'no text',
              child: _container(context, text: null),
            ),
          ],
        ),
      ],
    ),
  ),
);

/// [playgroundSetup] with every shortcut preset declared in a scope around the
/// container.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(
  context,
  reportShortcuts(simpleTooltipShortcuts, child: child),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumSimpleTooltipContainer(
    triggerLabel: args.triggerLabel.valueOf(context),
    text: args.text.build(context),
    shortcut: args.shortcut.build(context),
    side: args.side,
    touchTrigger: args.touchTrigger,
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
    build: (context) => inSimpleTooltipShortcutScope(
      _container(
        context,
        text: SimpleTooltipContainerTexts.detail,
        side: StratumOverlaySide.bottom,
      ),
    ),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _noteScenario = 'Editor - a button names its action below it';
const _toolbarScenario = 'Documents - a toolbar button at the right edge';
const _fieldScenario = 'Settings - a hint above a field label';
const _offScenario = 'Notes - a hint kept off for a moment';

const _noteTitle = SampleText(th: 'บันทึกประจำวัน', en: 'Daily note');
const _documentTitle = SampleText(th: 'รายงานประจำเดือน', en: 'Monthly report');
const _favorite = SampleText(th: 'ถูกใจ', en: 'Favorite');
const _favoriteHint = SampleText(
  th: 'ถูกใจเพื่อเปิดจากหน้าแรก',
  en: 'Favorite it to open from home',
);
const _fieldLabel = SampleText(th: 'ชื่อที่แสดง', en: 'Display name');
const _fieldInfo = SampleText(th: 'ข้อมูล', en: 'Info');
const _fieldHint = SampleText(
  th: 'ชื่อนี้แสดงในโปรไฟล์สาธารณะ',
  en: 'Shown on your public profile',
);

/// [children] in a padded column, with room around them for the bubble.
Widget _stage(BuildContext context, List<Widget> children) =>
    inSimpleTooltipShortcutScope(
      ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.xl)),
        gap: context.theme.space.md,
        children: children,
      ),
    );

Widget _noteScene(BuildContext context) => _stage(context, [
  Text(_noteTitle.of(context)),
  _container(context, side: StratumOverlaySide.bottom),
]);

Widget _toolbarScene(BuildContext context) => _stage(context, [
  Align(
    alignment: AlignmentDirectional.centerEnd,
    child: _container(
      context,
      text: _favoriteHint,
      side: StratumOverlaySide.start,
      icon: PhosphorIconsRegular.star,
      name: _favorite,
    ),
  ),
  Text(_documentTitle.of(context)),
]);

Widget _fieldScene(BuildContext context) => _stage(context, [
  RowLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.xs2,
    children: [
      Flexible(child: Text(_fieldLabel.of(context))),
      _container(
        context,
        text: _fieldHint,
        icon: PhosphorIconsRegular.info,
        name: _fieldInfo,
      ),
    ],
  ),
]);

Widget _offScene(BuildContext context) => _stage(context, [
  Text(_noteTitle.of(context)),
  _container(context, text: null),
]);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _noteScenario, scene: _noteScene),
    ExampleScenario(name: _toolbarScenario, scene: _toolbarScene),
    ExampleScenario(name: _fieldScenario, scene: _fieldScene),
    ExampleScenario(name: _offScenario, scene: _offScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
