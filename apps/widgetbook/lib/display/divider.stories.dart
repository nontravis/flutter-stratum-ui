import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'divider_knobs.dart';
import 'divider_figma_examples.dart';

part 'divider.stories.g.dart';
part 'divider.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumDivider();

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55609-36528%2C55609-36701',
  ),
  usage: _$usage,
  dos: [
    'Put the divider in a parent that bounds its length: a column with a '
        'width for the horizontal line, a row with a height for the vertical '
        'one.',
    'Use `customStyle` to recolor or thicken one line instead of wrapping '
        'it in another box.',
  ],
  donts: [
    'Use it as the resize edge of a side pane; the page layout draws its '
        'own side divider.',
    'Rely on the line to say where a group ends; headings and spacing carry '
        'that too.',
  ],
  accessibility: [
    'The line adds no node to the semantics tree, so a screen reader skips '
        'it.',
    'The line takes no focus and no tap, so it adds no Tab stop.',
    'The line keeps its 1 px thickness at 200% text scale.',
    'The line runs no animation, so reduced motion changes nothing.',
  ],
);

const meta = Meta(StratumDivider.new, argsType: DividerKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Divider',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The size of the box every divider story draws its line in.
const _stage = Size(280, 120);

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset(
    'Brand',
    (context) => WidgetStyle(
      backgroundColor: context.theme.color.background.color.brand,
    ),
  ),
  const Preset('Thick', _thick),
];

WidgetStyle _thick(BuildContext context) => const WidgetStyle(height: 4);

const _captionText = SampleText(th: 'หรือ', en: 'Or');

Preset<StratumDividerAddon> _captionAt(
  String name,
  StratumDividerCaptionPlace place,
) => Preset(
  name,
  (context) =>
      StratumDividerAddon.caption(_captionText.of(context), place: place),
);

StratumDividerAddon _slotAddon(BuildContext context) =>
    const StratumDividerAddon.slot(StratumSlot(name: 'Slot'));

final _addons = <Preset<StratumDividerAddon>>[
  const Preset.none(),
  _captionAt('Caption center', StratumDividerCaptionPlace.center),
  _captionAt('Caption start', StratumDividerCaptionPlace.start),
  _captionAt('Caption end', StratumDividerCaptionPlace.end),
  const Preset('Slot', _slotAddon),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
DividerKnobsArgs _knobs() => DividerKnobsArgs(
  addon: presetKnob('addon', _addons),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
DividerKnobsArgs _fixedKnobs() =>
    DividerKnobsArgs.fixed(addon: _addons.first, customStyle: _styles.first);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumDivider _frameChild(BuildContext context, DividerKnobsArgs args) =>
    const StratumDivider();

/// [divider] in a box that bounds both of its axes, centered.
Widget _inStage(Widget divider) => SizedBox.fromSize(
  size: _stage,
  child: Align(child: divider),
);

/// The divider of an Accessibility scenario: a horizontal line in a stage.
Widget _staged(BuildContext context) => _inStage(const StratumDivider());

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      playgroundSetup(context, _inStage(child), args),
  builder: (context, args) => StratumDivider(
    axis: args.axis,
    addon: args.addon.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// The side of the button pill a divider slot holds, in px: 68 by 32.
const _buttonSize = Size(68, 32);

/// A pill-shaped button on the line, as the design draws a slot addon.
Widget _button(BuildContext context) => ContainerLayout(
  style: WidgetStyle(
    width: _buttonSize.width,
    height: _buttonSize.height,
    alignment: Alignment.center,
    border: Border.all(color: context.theme.color.border.defaults.normal),
    borderRadius: BorderRadius.circular(context.theme.radius.full),
  ),
  child: Text(
    'Button',
    style: StratumTextStyle.body.s14.semiBold.colorPrimary.build(context),
  ),
);

/// Every addon of the divider with its caption: none, a caption at each
/// place, and a button in the slot.
final _variantAddons = <(String, StratumDividerAddon? Function(BuildContext))>[
  ('none', (_) => null),
  (
    'text start',
    (context) => StratumDividerAddon.caption(
      _captionText.of(context),
      place: StratumDividerCaptionPlace.start,
    ),
  ),
  (
    'text center',
    (context) => StratumDividerAddon.caption(
      _captionText.of(context),
      place: StratumDividerCaptionPlace.center,
    ),
  ),
  (
    'text end',
    (context) => StratumDividerAddon.caption(
      _captionText.of(context),
      place: StratumDividerCaptionPlace.end,
    ),
  ),
  ('button', (context) => StratumDividerAddon.slot(_button(context))),
];

/// The Variants story: each addon on both axes.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final axis in Axis.values)
      VariantSection(
        title: 'axis: ${axis.name}',
        cells: [
          for (final (caption, addon) in _variantAddons)
            VariantCell(
              caption: caption,
              child: Builder(
                builder: (context) =>
                    _inStage(StratumDivider(axis: axis, addon: addon(context))),
              ),
            ),
        ],
      ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _staged),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: dividerExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
