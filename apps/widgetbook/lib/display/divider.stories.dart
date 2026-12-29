import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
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

/// The words Figma writes on a divider and on its button.
const _variantCaption = SampleText(th: 'ข้อความ', en: 'Text');
const _variantButton = SampleText(th: 'ปุ่ม', en: 'Button');

/// The width of a horizontal variant and the height of a vertical one, in px.
const _variantLength = 280.0;

StratumDividerAddon _variantText(
  BuildContext context,
  StratumDividerCaptionPlace place,
) => StratumDividerAddon.caption(_variantCaption.of(context), place: place);

StratumDividerAddon _variantSlot(BuildContext context) =>
    StratumDividerAddon.slot(
      StratumButton(
        label: _variantButton.of(context),
        style: StratumButtonStyle.outline,
        size: WidgetSize.small,
        onPressed: () {},
      ),
    );

/// One Figma variant of the divider: its caption and the addon it draws.
final class _DividerVariant {
  const _DividerVariant(this.caption, [this.addon]);

  final String caption;
  final StratumDividerAddon? Function(BuildContext)? addon;
}

final _horizontalVariants = [
  const _DividerVariant('🔖 addon=NONE · 55609:36521'),
  _DividerVariant(
    '🔖 addon=TEXT_START · 55609:36526',
    (context) => _variantText(context, StratumDividerCaptionPlace.start),
  ),
  _DividerVariant(
    '🔖 addon=TEXT_CENTER · 55609:36527',
    (context) => _variantText(context, StratumDividerCaptionPlace.center),
  ),
  _DividerVariant(
    '🔖 addon=TEXT_END · 55609:36522',
    (context) => _variantText(context, StratumDividerCaptionPlace.end),
  ),
  const _DividerVariant('🔖 addon=BUTTON · 55609:36539', _variantSlot),
];

final _verticalVariants = [
  const _DividerVariant('🔖 addon=NONE · 55609:36760'),
  _DividerVariant(
    '🔖 addon=TEXT_TOP · 55609:36734',
    (context) => _variantText(context, StratumDividerCaptionPlace.start),
  ),
  _DividerVariant(
    '🔖 addon=TEXT_CENTER · 55609:36718',
    (context) => _variantText(context, StratumDividerCaptionPlace.center),
  ),
  _DividerVariant(
    '🔖 addon=TEXT_BOTTOM · 55609:36740',
    (context) => _variantText(context, StratumDividerCaptionPlace.end),
  ),
  const _DividerVariant('🔖 addon=BUTTON · 55609:36726', _variantSlot),
];

/// The Variants story: each addon on both axes.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'axis: ${Axis.horizontal.name}',
      cells: [
        for (final variant in _horizontalVariants)
          VariantCell(
            caption: variant.caption,
            child: FigmaFrame(
              width: _variantLength,
              child: Builder(
                builder: (context) =>
                    StratumDivider(addon: variant.addon?.call(context)),
              ),
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'axis: ${Axis.vertical.name}',
      cells: [
        for (final variant in _verticalVariants)
          VariantCell(
            caption: variant.caption,
            child: SizedBox(
              height: _variantLength,
              child: Builder(
                builder: (context) => StratumDivider(
                  axis: Axis.vertical,
                  addon: variant.addon?.call(context),
                ),
              ),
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
