import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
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
import 'steps_knobs.dart';

part 'steps.stories.g.dart';
part 'steps.stories.usage.g.dart';

/// Three steps along the width of the page.
@UsageExample.show()
Widget _checkout(BuildContext context) => const StratumSteps(
  steps: [
    StratumStep(title: 'Cart'),
    StratumStep(title: 'Address'),
    StratumStep(title: 'Payment'),
  ],
);

/// The same steps stacked down the page.
@UsageExample.show()
Widget _stacked(BuildContext context) => const StratumSteps(
  axis: Axis.vertical,
  steps: [
    StratumStep(title: 'Cart'),
    StratumStep(title: 'Address'),
    StratumStep(title: 'Payment'),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55970-98415%2C55979-100045',
  ),
  usage: _$usage,
  dos: [
    'Keep the list short and in order: each step is one stop of a flow with '
        'a fixed order.',
    'Switch the axis, not the steps, to fit a narrow screen: the same list '
        'draws on both axes.',
  ],
  donts: [
    'Put a step outside a StratumSteps: a step reads its axis and position '
        'from the list.',
    'Use steps for a flow with no fixed order; use tabs or a list instead.',
  ],
  accessibility: [
    'A screen reader reads each step as one list item, such as "Step 2 of 4, '
        'Shipping, current"; the mark itself is hidden from it.',
    'A completed mark shows a check, and a disabled mark is faded, so no '
        'status rests on color alone.',
    'The connectors add no node to the semantics tree.',
    'The steps take no focus and no tap, so they add no Tab stop.',
    'A change of status crossfades the mark and recolors the connector, and '
        'shows at once under reduced motion; a loading mark holds a still '
        'arc.',
  ],
);

const meta = Meta(StratumSteps.new, argsType: StepsKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Steps',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _cart = SampleText(th: 'ตะกร้า', en: 'Cart');
const _address = SampleText(th: 'ที่อยู่จัดส่ง', en: 'Address');
const _payment = SampleText(th: 'ชำระเงิน', en: 'Payment');
const _review = SampleText(th: 'ตรวจสอบ', en: 'Review');

const _booked = SampleText(th: 'จองแล้ว', en: 'Booked');
const _packed = SampleText(th: 'แพ็กของ', en: 'Packed');
const _shipped = SampleText(th: 'จัดส่ง', en: 'Shipped');
const _delivered = SampleText(th: 'ส่งถึงแล้ว', en: 'Delivered');

const _account = SampleText(th: 'สร้างบัญชี', en: 'Create account');
const _profile = SampleText(th: 'ข้อมูลส่วนตัว', en: 'Your profile');
const _done = SampleText(th: 'เสร็จสิ้น', en: 'All done');

List<StratumStep> _stepsOf(BuildContext context, List<SampleText> titles) => [
  for (final title in titles) StratumStep(title: title.of(context)),
];

/// The icon of each generated step under the icon style, in step order.
const _stepIcons = <IconData>[
  StratumIcons.shoppingCart,
  StratumIcons.mapPin,
  StratumIcons.creditCard,
  StratumIcons.checkCircle,
  StratumIcons.star,
];

/// The step status at [index] when [current] is the 1-based current step.
StratumStepStatus _statusAt(int index, int current, {required bool disable}) {
  if (index < current - 1) return StratumStepStatus.completed;
  if (index == current - 1) return StratumStepStatus.current;
  return disable ? StratumStepStatus.disabled : StratumStepStatus.incomplete;
}

/// The steps the Playground knobs describe: the earlier ones completed, the
/// current one carrying `loading` and `feedbackState`, the later ones
/// incomplete or disabled.
List<StratumStep> _knobSteps(StepsKnobsArgs args) {
  final count = args.steps;
  final current = args.currentStep.clamp(1, count);
  return [
    for (var index = 0; index < count; index++)
      StratumStep(
        title: '${args.title} ${index + 1}',
        status: _statusAt(index, current, disable: args.disableAfterCurrent),
        subtitle: args.showSubtitle ? args.subtitle : null,
        description: args.showDescription ? args.description : null,
        icon: args.showIcon ? Icon(_stepIcons[index]) : null,
        loading: index == current - 1 && args.loading,
        feedbackState: index == current - 1 ? args.feedbackState : null,
        content: args.showContent
            ? StratumSlot(name: 'Content ${index + 1}')
            : null,
      ),
  ];
}

/// A fresh set of knobs: one per constructor param, in constructor order.
StepsKnobsArgs _knobs() => StepsKnobsArgs(
  steps: IntArg(
    3,
    name: 'steps',
    style: const SliderIntArgStyle(min: 2, max: 5, divisions: 3),
  ),
  customSize: presetKnob('customSize', stepsCustomSizePresets),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  currentStep: IntArg(
    2,
    name: 'currentStep',
    style: const SliderIntArgStyle(min: 1, max: 5, divisions: 4),
  ),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.warning, FeedbackState.negative],
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
StepsKnobsArgs _fixedKnobs() => StepsKnobsArgs.fixed(
  customSize: stepsCustomSizePresets.first,
  customStyle: widgetStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSteps _frameChild(BuildContext context, StepsKnobsArgs args) =>
    const StratumSteps(steps: [StratumStep(title: 'Step')]);

/// The width of the box every steps story draws in, in px.
const double _stageWidth = 360;

/// [steps] in a box of a set width, so a horizontal list fills it and a
/// vertical one stacks inside it.
Widget _inStage(Widget steps) => SizedBox(width: _stageWidth, child: steps);

/// The steps of an Accessibility scenario: three steps in a stage.
Widget _staged(BuildContext context) => _inStage(
  StratumSteps(steps: _stepsOf(context, const [_cart, _address, _payment])),
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      playgroundSetup(context, _inStage(child), args),
  builder: (context, args) => StratumSteps(
    axis: args.axis,
    size: args.size,
    customSize: args.customSize.build(context),
    style: args.style,
    colored: args.colored,
    steps: _knobSteps(args),
    customStyle: args.customStyle.build(context),
  ),
);

/// The size and style pairs Figma draws, each with its caption: a number or
/// an icon in a soft disc when large, an outline icon or a dot when medium
/// or small.
const _looks = <(String, WidgetSize, StratumStepStyle)>[
  ('large number', WidgetSize.large, StratumStepStyle.number),
  ('large icon in a disc', WidgetSize.large, StratumStepStyle.icon),
  ('medium icon', WidgetSize.medium, StratumStepStyle.icon),
  ('medium dot', WidgetSize.medium, StratumStepStyle.dot),
  ('small dot', WidgetSize.small, StratumStepStyle.dot),
  ('small icon', WidgetSize.small, StratumStepStyle.icon),
];

/// Three steps, each with a short description: one done, one current, one
/// still to come.
List<StratumStep> _describedSteps(BuildContext context) => [
  StratumStep(
    title: _cart.of(context),
    status: StratumStepStatus.completed,
    description: '3 items in your bag',
  ),
  StratumStep(
    title: _address.of(context),
    status: StratumStepStatus.current,
    description: 'Where the parcel goes',
  ),
  StratumStep(title: _payment.of(context), description: 'Pick a card'),
];

/// The Variants story: every size and style on each axis, with a current
/// step and a description under each title.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final axis in Axis.values)
      VariantSection(
        title: 'axis: ${axis.name}',
        cells: [
          for (final (caption, size, style) in _looks)
            VariantCell(
              caption: caption,
              child: Builder(
                builder: (context) => _inStage(
                  StratumSteps(
                    axis: axis,
                    size: size,
                    style: style,
                    steps: _describedSteps(context),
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

const _checkoutScenario = 'Shop: checkout progress';
const _trackingScenario = 'Delivery: parcel tracking';
const _signupScenario = 'Onboarding: sign-up flow';

/// A surface the scene draws its content on.
Widget _card(BuildContext context, {required Widget child}) => ContainerLayout(
  style: WidgetStyle(
    width: _stageWidth,
    backgroundColor: context.theme.color.background.defaults.surface,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: SpaceDirectional.insetAll(context.theme.space.md),
  ),
  child: child,
);

Widget _checkoutScene(BuildContext context) => _card(
  context,
  child: StratumSteps(
    steps: _stepsOf(context, const [_cart, _address, _payment, _review]),
  ),
);

Widget _trackingScene(BuildContext context) => _card(
  context,
  child: StratumSteps(
    axis: Axis.vertical,
    steps: _stepsOf(context, const [_booked, _packed, _shipped, _delivered]),
  ),
);

Widget _signupScene(BuildContext context) => _card(
  context,
  child: StratumSteps(
    steps: _stepsOf(context, const [_account, _profile, _done]),
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _checkoutScenario, scene: _checkoutScene),
    ExampleScenario(name: _trackingScenario, scene: _trackingScene),
    ExampleScenario(name: _signupScenario, scene: _signupScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
