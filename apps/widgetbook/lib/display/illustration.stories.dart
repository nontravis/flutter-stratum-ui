import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'illustration_knobs.dart';

part 'illustration.stories.g.dart';
part 'illustration.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumIllustration(
  StratumIllustrationName.listIsEmpty,
  width: 240,
  semanticLabel: 'List is empty',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=957-21317',
  ),
  usage: _$usage,
  dos: [
    'Name each file under `illustrations.files` in the theme; the widget '
        'draws nothing for a name the theme lacks.',
    'Give the art a `semanticLabel`, or use `StratumIllustration.decorative` '
        'when the words beside it already say what it shows.',
    'Paint one-file art in the three key colors so it follows the theme; '
        'give a light and dark pair for art that keeps its own colors.',
  ],
  donts: [
    'Put third-party art in a public repository.',
    'Set a height beside a width unless the art should fit that box.',
  ],
  accessibility: [
    'Art reads as an image with its label, even while it loads or is missing; '
        'decorative art is skipped by a screen reader.',
    'The art keeps its width at 200% text scale.',
    'One-file art paints in the theme roles, so its contrast follows the '
        'theme.',
  ],
);

const meta = Meta(StratumIllustration.new, argsType: IllustrationKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Illustration',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width the pair and every example scene draws at, in px.
const _variantWidth = 200.0;

const _cartScenario = 'E-commerce: empty cart';
const _inboxScenario = 'Email: inbox is all caught up';
const _flightScenario = 'Travel: no flights match the dates';

const _cartLine = SampleText(
  th: 'ตะกร้าของคุณยังว่าง',
  en: 'Your cart is empty',
);
const _cartShop = SampleText(th: 'ร้านผ้าไหมบ้านนา', en: 'Baan Na Silk Shop');
const _cartTotal = SampleText(th: 'รวม ฿0.00', en: 'Total ฿0.00');
const _inboxMailbox = SampleText(
  th: 'somsri@example.com',
  en: 'somsri@example.com',
);
const _inboxSynced = SampleText(
  th: 'ซิงก์ล่าสุด 14:30',
  en: 'Last synced 14:30',
);
const _inboxTitle = SampleText(th: 'กล่องจดหมาย', en: 'Inbox');
const _inboxLine = SampleText(
  th: 'อ่านครบทุกฉบับแล้ว',
  en: 'You are all caught up',
);
const _flightRoute = SampleText(
  th: 'กรุงเทพฯ ไป เชียงใหม่',
  en: 'Bangkok to Chiang Mai',
);
const _flightDates = SampleText(th: '12 - 14 ธ.ค.', en: '12 - 14 Dec');
const _flightLine = SampleText(
  th: 'ไม่พบเที่ยวบินในวันที่เลือก',
  en: 'No flights on the dates you picked',
);

const _continueShopping = SampleText(
  th: 'เลือกซื้อต่อ',
  en: 'Continue shopping',
);
const _changeDates = SampleText(th: 'เปลี่ยนวันที่', en: 'Change dates');

/// A fresh set of knobs: one per constructor param other than `height`, in
/// constructor order.
IllustrationKnobsArgs _knobs() => IllustrationKnobsArgs(
  name: requiredPresetKnob('name', illustrationNamePresets),
  width: presetKnob('width', illustrationWidthPresets),
  height: presetKnob('height', illustrationHeightPresets),
  semanticLabel: requiredPresetKnob('semanticLabel', illustrationLabelPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
IllustrationKnobsArgs _fixedKnobs() => IllustrationKnobsArgs.fixed(
  name: illustrationNamePresets.first,
  width: illustrationWidthPresets.first,
  height: illustrationHeightPresets.first,
  semanticLabel: illustrationLabelPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumIllustration _frameChild(
  BuildContext context,
  IllustrationKnobsArgs args,
) => const StratumIllustration.decorative(IllustrationPlaceholders.flat);

/// The width of the Figma variants, in px.
const _figmaWidth = 256.0;

/// The labelled placeholder of each kind: flat and multi-color, each under the
/// name of a Figma variant, and a light and dark pair that follows the
/// toolbar's theme mode.
Widget _variantsGrid() => const VariantsGrid(
  sections: [
    VariantSection(
      title: 'kind',
      cells: [
        VariantCell(
          caption: '🏞️ image=LIST_IS_EMPTY · 56191:105296',
          child: FigmaFrame(
            width: _figmaWidth,
            child: StratumIllustration.decorative(
              IllustrationPlaceholders.flat,
              width: _figmaWidth,
            ),
          ),
        ),
        VariantCell(
          caption: '🏞️ image=DONE · 56191:105314',
          child: FigmaFrame(
            width: _figmaWidth,
            child: StratumIllustration.decorative(
              IllustrationPlaceholders.multiColor,
              width: _figmaWidth,
            ),
          ),
        ),
        VariantCell(
          caption: 'pair, light and dark by the theme mode',
          child: StratumIllustration.decorative(
            IllustrationPlaceholders.pair,
            width: _variantWidth,
          ),
        ),
      ],
    ),
  ],
);

/// One labelled multi-color placeholder, at the art's own size.
Widget _labelled(BuildContext context) => StratumIllustration(
  IllustrationPlaceholders.multiColor,
  semanticLabel: illustrationLabel.of(context),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) {
    final name = args.name.valueOf(context);
    final width = args.width.build(context);
    final height = args.height.build(context);
    return args.decorative
        ? StratumIllustration.decorative(name, width: width, height: height)
        : StratumIllustration(
            name,
            width: width,
            height: height,
            semanticLabel: args.semanticLabel.valueOf(context)(name),
          );
  },
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _labelled),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

/// The button of an empty state, which changes nothing when pressed.
Widget _action(BuildContext context, SampleText label) => StratumButton(
  label: label.of(context),
  style: StratumButtonStyle.outline,
  size: WidgetSize.medium,
  onPressed: () {},
);

/// The illustration, then [line], as an empty state draws them.
List<Widget> _emptyState(
  BuildContext context,
  StratumIllustrationName name,
  SampleText line,
) => [
  StratumIllustration.decorative(name, width: _variantWidth),
  Text(line.of(context)),
];

Widget _cartScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_cartShop.of(context)),
    ..._emptyState(context, StratumIllustrationName.listIsEmpty, _cartLine),
    Text(_cartTotal.of(context)),
    _action(context, _continueShopping),
  ],
);

Widget _inboxScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_inboxTitle.of(context)),
    Text(_inboxMailbox.of(context)),
    ..._emptyState(context, StratumIllustrationName.done, _inboxLine),
    Text(_inboxSynced.of(context)),
  ],
);

Widget _flightScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_flightRoute.of(context)),
    Text(_flightDates.of(context)),
    ..._emptyState(context, StratumIllustrationName.searching, _flightLine),
    _action(context, _changeDates),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _cartScenario, scene: _cartScene),
    ExampleScenario(name: _inboxScenario, scene: _inboxScene),
    ExampleScenario(name: _flightScenario, scene: _flightScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
