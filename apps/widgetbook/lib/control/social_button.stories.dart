import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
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
import 'social_button_knobs.dart';

part 'social_button.stories.g.dart';
part 'social_button.stories.usage.g.dart';

/// The callback the shown usage code passes; it signs in nobody.
void signInWithGoogle() {}

@UsageExample.show()
Widget _example(BuildContext context) => StratumSocialButton(
  brand: StratumSocialBrand.google,
  onPressed: signInWithGoogle,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55499-26099',
  ),
  usage: _$usage,
  dos: [
    'Offer only the providers your app supports, and put the one most people '
        'use first.',
    'Pass the same size to every button in a stack so the column reads as one '
        'block.',
    'Build your own StratumSocialBrand for a provider the package lacks: its '
        'name, one mark per style, and its filled colors.',
  ],
  donts: [
    'Use it for an action that is not authentication; that takes the Button.',
    'Hide the label on a screen with several providers unless a screen reader '
        'still hears each name.',
    'Redraw a provider mark in another color; keep the mark its brand '
        'publishes.',
  ],
  accessibility: [
    'A screen reader reads one button node named by the semantic label, else '
        'the label, even when the label is hidden; the mark is not read.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The target grows to the platform minimum around the drawn size, and the '
        'label scales and wraps with the text size.',
    'While loading, the button keeps its size, place, and Tab stop but runs '
        'nothing on a tap, Enter, or Space; a screen reader reads the name, '
        'then the loading label.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(StratumSocialButton.new, argsType: SocialButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Social button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma SocialButton set draws; the button has no other step.
const _socialSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

const _socialBrands = [
  StratumSocialBrand.google,
  StratumSocialBrand.x,
  StratumSocialBrand.facebook,
  StratumSocialBrand.apple,
  StratumSocialBrand.gitHub,
  StratumSocialBrand.microsoft,
  StratumSocialBrand.line,
];

const _hoverLabel = SampleText(
  th: 'วางตัวชี้บนปุ่ม',
  en: 'Rest the pointer on the button',
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SocialButtonKnobsArgs _knobs() => SocialButtonKnobsArgs(
  brand: requiredPresetKnob('brand', socialButtonBrandPresets),
  loadingLabel: presetKnob('loadingLabel', socialButtonLoadingLabelPresets),
  style: EnumArg<StratumBrandButtonStyle>(
    StratumBrandButtonStyle.outline,
    name: 'style',
    values: StratumBrandButtonStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _socialSizes),
  customHeight: presetKnob('customHeight', socialButtonCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', socialButtonCustomStylePresets),
  metrics: presetKnob('metrics', socialButtonMetricsPresets),
  spinnerMetrics: presetKnob(
    'spinnerMetrics',
    socialButtonSpinnerMetricsPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SocialButtonKnobsArgs _fixedKnobs() => SocialButtonKnobsArgs.fixed(
  brand: socialButtonBrandPresets.first,
  loadingLabel: socialButtonLoadingLabelPresets.first,
  customHeight: socialButtonCustomHeightPresets.first,
  customStyle: socialButtonCustomStylePresets.first,
  metrics: socialButtonMetricsPresets.first,
  spinnerMetrics: socialButtonSpinnerMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSocialButton _frameChild(
  BuildContext context,
  SocialButtonKnobsArgs args,
) => const StratumSocialButton(
  brand: StratumSocialBrand.google,
  onPressed: null,
);

/// The Google button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) =>
    StratumSocialButton(brand: StratumSocialBrand.google, onPressed: () {});

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แบบเส้นขอบ', en: 'Outline'),
    cue: const SampleText(
      th: 'เส้นขอบที่มองเห็นรอบปุ่ม',
      en: 'A visible border around the button',
    ),
    build: (context) =>
        StratumSocialButton(brand: StratumSocialBrand.apple, onPressed: () {}),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => const StratumSocialButton(
      brand: StratumSocialBrand.google,
      onPressed: null,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนเครื่องหมายและข้อความ',
      en: 'The spinner shape in place of the mark and label',
    ),
    build: (context) => StratumSocialButton(
      brand: StratumSocialBrand.google,
      loading: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เฉพาะเครื่องหมาย', en: 'Mark only'),
    cue: const SampleText(
      th: 'เครื่องหมายของผู้ให้บริการอย่างเดียว ผู้อ่านหน้าจออ่านชื่อให้',
      en: 'The provider mark alone, named for a screen reader',
    ),
    build: (context) => StratumSocialButton(
      brand: StratumSocialBrand.google,
      showTitle: false,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: _hoverLabel,
  build: (context, triggered) => StratumSocialButton(
    brand: StratumSocialBrand.google,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// The states one Variants row draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  bool disabled,
  bool loading,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    disabled: false,
    loading: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    disabled: false,
    loading: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    disabled: false,
    loading: false,
  ),
  (
    name: 'loading',
    state: FullWidgetState.normal,
    disabled: false,
    loading: true,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    disabled: true,
    loading: false,
  ),
];

/// Every brand at every style, state, and size: one section per style and
/// state, one cell per brand and size.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumBrandButtonStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final brand in _socialBrands)
              for (final size in _socialSizes)
                VariantCell(
                  caption: '${brand.name}, ${size.name}',
                  child: StratumSocialButton(
                    brand: brand,
                    style: style,
                    size: size,
                    state: variant.state,
                    disabled: variant.disabled,
                    loading: variant.loading,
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
  builder: (context, args) => StratumSocialButton(
    brand: args.brand.valueOf(context),
    label: args.label,
    semanticLabel: args.semanticLabel,
    loadingLabel: args.loadingLabel.build(context),
    showTitle: args.showTitle,
    style: args.style,
    size: args.size,
    customHeight: args.customHeight.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    spinnerMetrics: args.spinnerMetrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

/// The Figma examples, in Figma order; the built-in label draws each text.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Continue with Facebook',
    build: (context) => StratumSocialButton(
      brand: StratumSocialBrand.facebook,
      style: StratumBrandButtonStyle.filled,
      size: WidgetSize.large,
      showTitle: true,
      onPressed: reportCallback(context, 'onPressed'),
    ),
  ),
  (
    caption: 'Continue with Google',
    build: (context) => StratumSocialButton(
      brand: StratumSocialBrand.google,
      style: StratumBrandButtonStyle.filled,
      size: WidgetSize.large,
      showTitle: true,
      onPressed: reportCallback(context, 'onPressed'),
    ),
  ),
  (
    caption: 'Continue with Apple',
    build: (context) => StratumSocialButton(
      brand: StratumSocialBrand.apple,
      style: StratumBrandButtonStyle.filled,
      size: WidgetSize.large,
      showTitle: true,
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
