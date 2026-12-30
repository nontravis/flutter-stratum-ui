import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'shortcut_group_knobs.dart';

part 'shortcut_group.stories.g.dart';
part 'shortcut_group.stories.usage.g.dart';

/// A hint beside a menu item.
@UsageExample.show()
Widget _menuHint(BuildContext context) => const StratumShortcutGroup(
  keys: [StratumKey.command(), StratumKey.shift(), StratumKey.character('P')],
  style: StratumShortcutStyle.subtle,
);

/// Caps that sink while the user holds Command and S.
@UsageExample.show()
Widget _pressingKeys(BuildContext context) => const StratumShortcutGroup(
  keys: [StratumKey.command(), StratumKey.character('S')],
  pressesOnKey: true,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56032-101547',
  ),
  usage: _$usage,
  dos: [
    'Order the keys by platform convention and end with the action key.',
    'Use the subtle style in dense rows such as menu items, so the hint does '
        'not compete with the label.',
    'Set onColor when the hint sits on a dark or brand-colored surface, even '
        'for a single key.',
  ],
  donts: [
    'Leave an unused modifier in the list: a gap reads as a missing key.',
    'Show Command on Windows or Linux; show Control there instead.',
    'Bind the shortcut through the group: the app\'s own Shortcuts and '
        'Actions run it.',
  ],
  accessibility: [
    'Reads one phrase of the key names, such as "Command Shift P"; '
        'semanticLabel replaces it, and a key\'s label replaces its name.',
    'The caps take no focus and no tap, and never take a key event from the '
        'app.',
    'An empty semanticLabel stops a debug build; wrap the widget in '
        'ExcludeSemantics for no screen-reader node.',
    'The sink jumps when motion is reduced, and the caps grow with text.',
  ],
);

const _commandShiftP = [
  StratumKey.command(),
  StratumKey.shift(),
  StratumKey.character('P'),
];

final _keyLists = <RequiredPreset<List<StratumKey>>>[
  RequiredPreset('Command Shift P', (context) => _commandShiftP),
  RequiredPreset(
    'Command S',
    (context) => const [StratumKey.command(), StratumKey.character('S')],
  ),
  RequiredPreset(
    'Ctrl Alt Delete',
    (context) => const [
      StratumKey.control(label: 'Ctrl'),
      StratumKey.option(label: 'Alt'),
      StratumKey.character('Delete', logicalKey: LogicalKeyboardKey.delete),
    ],
  ),
  RequiredPreset('Esc', (context) => const [StratumKey.character('Esc')]),
];

const _paletteLabel = SampleText(
  th: 'เปิดแถบคำสั่ง',
  en: 'Open the command palette',
);

final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _paletteLabel.of(context)),
];

const meta = Meta(StratumShortcutGroup.new, argsType: ShortcutGroupKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Shortcut group',
  path: CatalogFolder.shortcut,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ShortcutGroupKnobsArgs _knobs() => ShortcutGroupKnobsArgs(
  keys: requiredPresetKnob('keys', _keyLists),
  customHeight: presetKnob('customHeight', shortcutGroupCustomHeightPresets),
  customWidth: presetKnob('customWidth', shortcutGroupCustomWidthPresets),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  metrics: presetKnob('metrics', shortcutGroupMetricsPresets),
  shortcutMetrics: presetKnob(
    'shortcutMetrics',
    shortcutGroupShortcutMetricsPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ShortcutGroupKnobsArgs _fixedKnobs() => ShortcutGroupKnobsArgs.fixed(
  keys: _keyLists.first,
  customHeight: shortcutGroupCustomHeightPresets.first,
  customWidth: shortcutGroupCustomWidthPresets.first,
  semanticLabel: _semanticLabels.first,
  customStyle: widgetStylePresets.first,
  metrics: shortcutGroupMetricsPresets.first,
  shortcutMetrics: shortcutGroupShortcutMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumShortcutGroup _frameChild(
  BuildContext context,
  ShortcutGroupKnobsArgs args,
) => const StratumShortcutGroup(keys: _commandShiftP);

/// Every key Figma's group shows, in the order Figma draws them.
const _figmaKeys = [
  StratumKey.command(),
  StratumKey.control(),
  StratumKey.shift(),
  StratumKey.option(),
  StratumKey.character('S'),
];

const _figmaSizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

/// One section: a group of every Figma key at each size, on the brand surface
/// when [onColor] is true.
VariantSection _variantSection(
  StratumShortcutStyle style, {
  required bool onColor,
}) => VariantSection(
  title: '${style.name}${onColor ? ', onColor' : ''}',
  onColor: onColor,
  cells: [
    for (final size in _figmaSizes)
      VariantCell(
        caption: size.name,
        child: StratumShortcutGroup(
          keys: _figmaKeys,
          style: style,
          size: size,
          onColor: onColor,
        ),
      ),
  ],
);

/// Every style, size, and onColor value of the Figma set.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumShortcutStyle.values)
      for (final onColor in const [false, true])
        _variantSection(style, onColor: onColor),
  ],
);

/// A group that listens to its keys.
Widget _component(BuildContext context) =>
    const StratumShortcutGroup(keys: _commandShiftP, pressesOnKey: true);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumShortcutGroup(
    keys: args.keys.valueOf(context),
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    onColor: args.onColor,
    pressesOnKey: args.pressesOnKey,
    semanticLabel: args.semanticLabel.build(context),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    shortcutMetrics: args.shortcutMetrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _component),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _editorScenario = 'Code editor: command palette entries';
const _slidesScenario = 'Presentation: presenter bar on a brand surface';
const _shopScenario = 'E-commerce: quick product search tip';

const _palette = SampleText(th: 'แถบคำสั่ง', en: 'Command palette');
const _openFile = SampleText(th: 'เปิดไฟล์ main.dart', en: 'Open main.dart');
const _findAll = SampleText(th: 'ค้นหาในทุกไฟล์', en: 'Find in all files');

const _nextSlide = SampleText(th: 'สไลด์ถัดไป', en: 'Next slide');
const _endShow = SampleText(th: 'จบการนำเสนอ', en: 'End the show');
const _slidePart = 'slide preview';

const _searchTip = SampleText(
  th: 'ค้นหาสินค้าได้เร็วขึ้น กด',
  en: 'Search products faster, press',
);
const _cartPart = 'product grid, 128 items from ฿59';

/// One menu row: [label] at the start and its shortcut at the end.
Widget _menuRow(
  BuildContext context,
  SampleText label,
  List<StratumKey> keys,
) => RowLayout(
  gap: context.theme.space.md,
  children: [
    Expanded(child: Text(label.of(context))),
    StratumShortcutGroup(
      keys: keys,
      style: StratumShortcutStyle.subtle,
      size: WidgetSize.small,
    ),
  ],
);

/// The width of the editor's menu, in px.
const _menuWidth = 300.0;

Widget _editorScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: ContainerLayout(
    style: const WidgetStyle(width: _menuWidth),
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        _menuRow(context, _palette, _commandShiftP),
        _menuRow(context, _openFile, const [
          StratumKey.command(),
          StratumKey.character('P'),
        ]),
        _menuRow(context, _findAll, const [
          StratumKey.command(),
          StratumKey.shift(),
          StratumKey.character('F'),
        ]),
      ],
    ),
  ),
);

Widget _slidesScene(BuildContext context) {
  final onColorText = StratumTextStyle.body.colorPrimaryOnColor.build(context);
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      const StratumSlot(name: _slidePart),
      // Each hint keeps its text beside its keys, and a hint that does not
      // fit the bar's width moves to the next line.
      WrapLayout(
        gap: context.theme.space.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        style: WidgetStyle(
          backgroundColor: context.theme.color.brand.normal,
          borderRadius: BorderRadius.circular(context.theme.radius.md),
          padding: EdgeInsets.all(context.theme.space.sm),
        ),
        children: [
          for (final (label, key) in const [
            (_nextSlide, StratumKey.character('→')),
            (_endShow, StratumKey.character('Esc')),
          ])
            WrapLayout(
              gap: context.theme.space.md,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(label.of(context), style: onColorText),
                StratumShortcutGroup(keys: [key], onColor: true),
              ],
            ),
        ],
      ),
    ],
  );
}

Widget _shopScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    WrapLayout(
      gap: context.theme.space.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(_searchTip.of(context)),
        const StratumShortcutGroup(
          keys: [StratumKey.command(), StratumKey.character('K')],
          pressesOnKey: true,
        ),
      ],
    ),
    const StratumSlot(name: _cartPart),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _editorScenario, scene: _editorScene),
    ExampleScenario(name: _slidesScenario, scene: _slidesScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
