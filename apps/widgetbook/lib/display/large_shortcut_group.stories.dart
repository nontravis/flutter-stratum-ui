import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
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
import 'large_shortcut_group_knobs.dart';
import 'shortcut_figma_examples.dart';
import '../kit/example_gallery.dart';

part 'large_shortcut_group.stories.g.dart';
part 'large_shortcut_group.stories.usage.g.dart';

/// An onboarding step that teaches quick search.
@UsageExample.show()
Widget _quickSearch(BuildContext context) => const StratumLargeShortcutGroup(
  keys: [StratumKey.command(), StratumKey.character('K')],
);

/// Black caps on a dark surface that sink while the user holds the keys.
@UsageExample.show()
Widget _darkKeys(BuildContext context) => const StratumLargeShortcutGroup(
  keys: [StratumKey.command(), StratumKey.shift(), StratumKey.character('Z')],
  darkKeys: true,
  showBackground: false,
);

/// One cap in your own layout, such as a keyboard map.
@UsageExample.show()
Widget _oneKey(BuildContext context) =>
    const StratumLargeShortcut(keyboardKey: StratumKey.character('K'));

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56034-101553',
  ),
  usage: _$usage,
  dos: [
    'Keep the combination to five keys or fewer, so it stays readable at a '
        'glance.',
    'Pair it with text that names the action, such as "Search everything".',
    'Leave pressesOnKey on, its default, where the user is invited to try '
        'the shortcut.',
  ],
  donts: [
    'Use it beside a menu item or in a table cell; use the Shortcut group '
        'there.',
    'Lay single caps of your own with it; use StratumLargeShortcut for one '
        'cap in your own layout.',
    'Show Command on Windows or Linux; show Control there instead.',
    'Bind the shortcut through the caps: the app\'s own Shortcuts and '
        'Actions run it.',
  ],
  accessibility: [
    'Reads one phrase of the key names, such as "Command K"; semanticLabel '
        'replaces it, and a key\'s label replaces its name.',
    'The caps take no focus and no tap, and never take a key event from the '
        'app.',
    'An empty semanticLabel stops a debug build; wrap the widget in '
        'ExcludeSemantics for no screen-reader node.',
    'The sink jumps when motion is reduced, and the caps grow with text.',
  ],
);

const _commandK = [StratumKey.command(), StratumKey.character('K')];

final _keyLists = <RequiredPreset<List<StratumKey>>>[
  RequiredPreset('Command K', (context) => _commandK),
  RequiredPreset(
    'Command Shift P',
    (context) => const [
      StratumKey.command(),
      StratumKey.shift(),
      StratumKey.character('P'),
    ],
  ),
  RequiredPreset(
    'Ctrl Alt Delete',
    (context) => const [
      StratumKey.control(label: 'Ctrl'),
      StratumKey.option(label: 'Alt'),
      StratumKey.character('Delete', logicalKey: LogicalKeyboardKey.delete),
    ],
  ),
  RequiredPreset('Every Figma key', (context) => _figmaKeys),
];

const _searchLabel = SampleText(th: 'ค้นหาทุกอย่าง', en: 'Search everything');

final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _searchLabel.of(context)),
];

const meta = Meta(
  StratumLargeShortcutGroup.new,
  argsType: LargeShortcutGroupKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Large shortcut group',
  path: CatalogFolder.shortcut,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
LargeShortcutGroupKnobsArgs _knobs() => LargeShortcutGroupKnobsArgs(
  keys: requiredPresetKnob('keys', _keyLists),
  customHeight: presetKnob(
    'customHeight',
    largeShortcutGroupCustomHeightPresets,
  ),
  customWidth: presetKnob('customWidth', largeShortcutGroupCustomWidthPresets),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  largeShortcutMetrics: presetKnob(
    'largeShortcutMetrics',
    largeShortcutGroupLargeShortcutMetricsPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
LargeShortcutGroupKnobsArgs _fixedKnobs() => LargeShortcutGroupKnobsArgs.fixed(
  keys: _keyLists.first,
  customHeight: largeShortcutGroupCustomHeightPresets.first,
  customWidth: largeShortcutGroupCustomWidthPresets.first,
  semanticLabel: _semanticLabels.first,
  customStyle: widgetStylePresets.first,
  largeShortcutMetrics: largeShortcutGroupLargeShortcutMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumLargeShortcutGroup _frameChild(
  BuildContext context,
  LargeShortcutGroupKnobsArgs args,
) => const StratumLargeShortcutGroup(keys: _commandK);

/// Every key Figma's set shows, in the order Figma draws them.
const _figmaKeys = [
  StratumKey.shift(),
  StratumKey.control(),
  StratumKey.option(),
  StratumKey.command(),
  StratumKey.character('S'),
];

/// Every darkKeys and showBackground value of the Figma set; the dark caps
/// sit on the brand surface.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final darkKeys in const [false, true])
      VariantSection(
        title: 'darkKeys: $darkKeys',
        onColor: darkKeys,
        cells: [
          for (final showBackground in const [true, false])
            VariantCell(
              caption: 'showBackground: $showBackground',
              child: StratumLargeShortcutGroup(
                keys: _figmaKeys,
                darkKeys: darkKeys,
                showBackground: showBackground,
              ),
            ),
        ],
      ),
  ],
);

/// A shortcut that listens to its keys.
Widget _component(BuildContext context) =>
    const StratumLargeShortcutGroup(keys: _commandK);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumLargeShortcutGroup(
    keys: args.keys.valueOf(context),
    showBackground: args.showBackground,
    darkKeys: args.darkKeys,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    pressesOnKey: args.pressesOnKey,
    semanticLabel: args.semanticLabel.build(context),
    customStyle: args.customStyle.build(context),
    largeShortcutMetrics: args.largeShortcutMetrics.build(context),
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

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: largeShortcutGroupExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
