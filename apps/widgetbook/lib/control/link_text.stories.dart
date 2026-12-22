import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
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
import 'link_text_knobs.dart';

part 'link_text.stories.g.dart';
part 'link_text.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumLinkText(
  text: 'Terms and conditions',
  onPressed: () {
    // Open the terms page with your router; Stratum never opens an address.
  },
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55607-36355',
  ),
  usage: _$usage,
  dos: [
    'Name the destination in two to five words, such as "terms & '
        'conditions"; screen reader users list links out of context.',
    'Set `isExternal` whenever the link leaves the product, so the icon and '
        'the screen reader say so.',
    'Open the address in `onPressed` with your own router or launcher.',
    'For text that holds links, use `LinkifiedText`.',
  ],
  donts: [
    'Use it as the main call to action, or for a tap that submits, saves, or '
        'deletes; use a button instead.',
    'Use it to move between top-level sections; use the navigation instead.',
    'Write "click here" or "learn more" alone as the text.',
  ],
  accessibility: [
    'A screen reader announces a link labelled by its text; an external link '
        'adds "opens in a new tab", or `externalLabel`, to that label.',
    'Tab reaches each link in reading order and Enter runs it; Space does not '
        'run it and keeps scrolling the page where the platform binds it to '
        'scrolling.',
    'A disabled link, or one with no `onPressed`, is no Tab stop and reads '
        'disabled.',
    'The underline and the outside icon keep the link recognizable without '
        'color.',
    'The target grows to the platform minimum around the drawn words.',
    'The color and underline change keeps its fade when motion is reduced.',
  ],
);

const meta = Meta(StratumLinkText.new, argsType: LinkTextKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Link text',
  path: CatalogFolder.link,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma LinkText set draws; the link has no other step.
const _linkSizes = [WidgetSize.medium, WidgetSize.small];

const _termsLabel = SampleText(
  th: 'ข้อกำหนดและเงื่อนไข',
  en: 'terms & conditions',
);
const _eventLabel = SampleText(th: 'ดูกิจกรรมของคุณ', en: 'View your event');
const _moreLabel = SampleText(th: 'อ่านเพิ่มเติม', en: 'Learn more');
const _opensLabel = SampleText(th: 'เปิดหน้าใหม่', en: 'Opens a new page');

final _texts = <RequiredPreset<String>>[
  RequiredPreset('Terms', (context) => _termsLabel.of(context)),
  RequiredPreset('Event', (context) => _eventLabel.of(context)),
  RequiredPreset('Long', (context) => SampleTexts.message.of(context)),
];

const _readLabel = SampleText(
  th: 'อ่านข้อกำหนดและเงื่อนไข',
  en: 'Read the terms and conditions',
);

final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Read the terms', (context) => _readLabel.of(context)),
];

final _externalLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _opensLabel.of(context)),
];

final _customStyles = <Preset<StratumLinkTextStyle>>[
  const Preset.none(),
  Preset(
    'Brand color',
    (context) =>
        StratumLinkTextStyle(color: context.theme.color.text.color.brand),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
LinkTextKnobsArgs _knobs() => LinkTextKnobsArgs(
  text: requiredPresetKnob('text', _texts),
  externalLabel: presetKnob('externalLabel', _externalLabels),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _linkSizes),
  customWidth: presetKnob('customWidth', linkTextCustomWidthPresets),
  customHeight: presetKnob('customHeight', linkTextCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  metrics: presetKnob('metrics', linkTextMetricsPresets),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
LinkTextKnobsArgs _fixedKnobs() => LinkTextKnobsArgs.fixed(
  text: _texts.first,
  externalLabel: _externalLabels.first,
  semanticLabel: _semanticLabels.first,
  customWidth: linkTextCustomWidthPresets.first,
  customHeight: linkTextCustomHeightPresets.first,
  metrics: linkTextMetricsPresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumLinkText _frameChild(BuildContext context, LinkTextKnobsArgs args) =>
    const StratumLinkText(text: 'Terms and conditions');

/// The link at its defaults, the Accessibility scenarios' component.
Widget _link(BuildContext context) =>
    StratumLinkText(text: _termsLabel.of(context), onPressed: () {});

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ลิงก์ปกติ', en: 'Enabled'),
    cue: const SampleText(th: 'เส้นใต้คำ', en: 'The underline'),
    build: _link,
  ),
  AccessibilityState(
    name: const SampleText(th: 'ลิงก์ภายนอก', en: 'External'),
    cue: const SampleText(
      th: 'ไอคอนลูกศรออกนอกกรอบ',
      en: 'The outside-link icon',
    ),
    build: (context) => StratumLinkText(
      text: _eventLabel.of(context),
      isExternal: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ข้อความจางลง และไม่มีวงโฟกัส',
      en: 'Fainter words and no focus ring',
    ),
    build: (context) => StratumLinkText(
      text: _termsLabel.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนลิงก์',
    en: 'Rest the pointer on the link',
  ),
  build: (context, triggered) => StratumLinkText(
    text: _termsLabel.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// The states one Variants row draws, with the label beside each.
typedef _VariantState = ({String name, FullWidgetState state, bool disabled});

const _variantStates = <_VariantState>[
  (name: 'normal', state: FullWidgetState.normal, disabled: false),
  (name: 'hovered', state: FullWidgetState.hovered, disabled: false),
  (name: 'pressed', state: FullWidgetState.pressed, disabled: false),
  (name: 'disabled', state: FullWidgetState.normal, disabled: true),
];

/// Every size and state, with and without the outside icon and the
/// underline, one section per size and state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final size in _linkSizes)
      for (final variant in _variantStates)
        VariantSection(
          title: '${size.name} ${variant.name}',
          cells: [
            for (final external in [false, true])
              for (final underlined in [true, false])
                VariantCell(
                  caption:
                      '${external ? 'external' : 'internal'}, '
                      '${underlined ? 'underlined' : 'plain'}',
                  child: StratumLinkText(
                    text: _termsLabel.of(context),
                    isExternal: external,
                    underlined: underlined,
                    size: size,
                    state: variant.state,
                    disabled: variant.disabled,
                    onPressed: () {},
                  ),
                ),
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumLinkText(
    text: args.text.valueOf(context),
    onPressed: reportCallback(context, 'onPressed'),
    isExternal: args.isExternal,
    externalLabel: args.externalLabel.build(context),
    semanticLabel: args.semanticLabel.build(context),
    underlined: args.underlined,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    metrics: args.metrics.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _link,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _consentLead = SampleText(th: 'ฉันยอมรับ', en: "I agree to Stratum's");
const _addressLabel = SampleText(
  th: 'https://stratumkit.com/',
  en: 'https://stratumkit.com/',
);

/// The gap between the lead-in and the link on one line.
const _leadGap = 6.0;

/// The Figma examples: the consent row, then three links of one size.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'A consent line, "I agree to Stratum\'s terms & conditions"',
    build: (context) => RowLayout(
      gap: _leadGap,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(_consentLead.of(context)),
        StratumLinkText(
          text: _termsLabel.of(context),
          size: WidgetSize.medium,
          onPressed: reportCallback(context, 'onPressed'),
        ),
      ],
    ),
  ),
  (
    caption: 'A bare address on its own line',
    build: (context) => StratumLinkText(
      text: _addressLabel.of(context),
      size: WidgetSize.medium,
      onPressed: reportCallback(context, 'onPressed'),
    ),
  ),
  (
    caption: 'A link that leaves the product',
    build: (context) => StratumLinkText(
      text: _eventLabel.of(context),
      isExternal: true,
      size: WidgetSize.medium,
      onPressed: reportCallback(context, 'onPressed'),
    ),
  ),
  (
    caption: 'A quiet link after a content block',
    build: (context) => StratumLinkText(
      text: _moreLabel.of(context),
      underlined: false,
      size: WidgetSize.medium,
      onPressed: reportCallback(context, 'onPressed'),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
