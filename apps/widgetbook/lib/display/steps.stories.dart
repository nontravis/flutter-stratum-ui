import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_steps_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
    'A step with onPressed reads as a button, takes focus in step order, and '
        'takes a tap, Enter, or Space; a step without it adds no Tab stop.',
    'The icon style carries a warning or error as description text, so no '
        'reader has to tell colors apart; the number and dot styles show a '
        'distinct mark.',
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
  PhosphorIconsRegular.shoppingCart,
  PhosphorIconsRegular.mapPin,
  PhosphorIconsRegular.creditCard,
  PhosphorIconsRegular.checkCircle,
  PhosphorIconsRegular.star,
];

/// The step status at [index] when [current] is the 1-based current step.
StratumStepStatus _statusAt(int index, int current, {required bool disable}) {
  if (index < current - 1) return StratumStepStatus.completed;
  if (index == current - 1) return StratumStepStatus.current;
  return disable ? StratumStepStatus.disabled : StratumStepStatus.incomplete;
}

/// The sample description that names the problem of a feedback step, so the
/// icon style never draws a warning or error without text.
const _feedbackProblem = 'The street is missing from the address';

/// Whether the Playground may draw the icon style: the style knob when set,
/// else the first style the size knob draws, and when neither is set the size
/// is not known here, so it may.
bool _mayDrawIconStyle(StepsKnobsArgs args) {
  final style = args.style;
  if (style != null) return style == StratumStepStyle.icon;
  final size = args.size;
  return size == null ||
      StratumStepsMetrics.stylesOf(size).first == StratumStepStyle.icon;
}

/// The description of the step at [index]: the knob's when it holds text, or
/// the sample problem on the feedback step when the Playground may draw the
/// icon style.
String? _descriptionAt(StepsKnobsArgs args, int index, int current) {
  if (args.showDescription && args.description.trim().isNotEmpty) {
    return args.description;
  }
  final isFeedback = index == current - 1 && args.feedbackState != null;
  return isFeedback && _mayDrawIconStyle(args) ? _feedbackProblem : null;
}

/// The steps the Playground knobs describe: the earlier ones completed, the
/// current one carrying `loading` and `feedbackState`, the later ones
/// incomplete or disabled; the completed ones take a press when the
/// `pressable` knob is on.
List<StratumStep> _knobSteps(BuildContext context, StepsKnobsArgs args) {
  final count = args.steps;
  final current = args.currentStep.clamp(1, count);
  final press = reportCallback(context, 'onPressed');
  return [
    for (var index = 0; index < count; index++)
      StratumStep(
        title: '${args.title} ${index + 1}',
        status: _statusAt(index, current, disable: args.disableAfterCurrent),
        onPressed: args.pressable && index < current - 1 ? press : null,
        subtitle: args.showSubtitle ? args.subtitle : null,
        description: _descriptionAt(args, index, current),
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
StepsKnobsArgs _knobs() {
  late final _StyleArg style;
  final size = _SizeArg(() => style.value);
  style = _StyleArg(() => size.value);
  return _stepsKnobs(style, size);
}

StepsKnobsArgs _stepsKnobs(_StyleArg style, _SizeArg size) => StepsKnobsArgs(
  steps: IntArg(
    3,
    name: 'steps',
    style: const SliderIntArgStyle(min: 2, max: 5, divisions: 3),
  ),
  style: style,
  size: size,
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

void _noop() {}

/// The steps of an Accessibility scenario: three steps in a stage that each
/// take a press, the last of them disabled, so the scenarios show a focus stop
/// and a hit rect on the first two and an inert disabled step.
Widget _staged(BuildContext context) => _inStage(
  StratumSteps(
    steps: [
      StratumStep(
        title: _cart.of(context),
        status: StratumStepStatus.completed,
        onPressed: _noop,
      ),
      StratumStep(
        title: _address.of(context),
        status: StratumStepStatus.current,
        onPressed: _noop,
      ),
      StratumStep(
        title: _payment.of(context),
        status: StratumStepStatus.disabled,
        onPressed: _noop,
      ),
    ],
  ),
);

/// The sizes Figma draws steps at, smallest first.
const _stepSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The `size` knob: offers only the sizes that draw the picked style, since
/// Figma draws each style at some sizes only and a debug build stops on any
/// other pair.
class _SizeArg extends NullableEnumArg<WidgetSize> {
  _SizeArg(this._style) : super(null, name: 'size', values: WidgetSize.values);

  final StratumStepStyle? Function() _style;

  @override
  Field<WidgetSize> get field {
    final style = _style();
    return ObjectDropdownField<WidgetSize>(
      name: 'value',
      values: [
        for (final size in values)
          if (style == null ||
              StratumStepsMetrics.stylesOf(size).contains(style))
            size,
      ],
      initialValue: value,
      labelBuilder: EnumArg.enumLabelBuilder,
    );
  }
}

/// The `style` knob: offers only the styles the picked size draws.
class _StyleArg extends NullableEnumArg<StratumStepStyle> {
  _StyleArg(this._size)
    : super(null, name: 'style', values: StratumStepStyle.values);

  final WidgetSize? Function() _size;

  @override
  Field<StratumStepStyle> get field {
    final size = _size();
    return ObjectDropdownField<StratumStepStyle>(
      name: 'value',
      values: [
        for (final style in values)
          if (size == null ||
              StratumStepsMetrics.stylesOf(size).contains(style))
            style,
      ],
      initialValue: value,
      labelBuilder: EnumArg.enumLabelBuilder,
    );
  }
}

/// The size the Playground draws at when no size is picked: the theme's
/// default size, or when that size does not draw the picked style, the
/// smallest size that does. A picked size always draws the picked style, as
/// the two knobs offer only values that fit each other.
WidgetSize? _sizeDrawing(BuildContext context, StepsKnobsArgs args) {
  final style = args.style;
  if (style == null || args.size != null) return args.size;
  final size = context
      .themeData(null)
      .defaultWidgetSize
      .valueForWindow(() => context.windowSize);
  if (StratumStepsMetrics.stylesOf(size).contains(style)) return null;
  return _stepSizes.firstWhere(
    (step) => StratumStepsMetrics.stylesOf(step).contains(style),
  );
}

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      playgroundSetup(context, _inStage(child), args),
  builder: (context, args) => StratumSteps(
    axis: args.axis,
    size: _sizeDrawing(context, args),
    customSize: args.customSize.build(context),
    style: args.style,
    colored: args.colored,
    steps: _knobSteps(context, args),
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
const _addressScenario = 'Marketplace: address needs a fix';
const _revisitScenario = 'Booking: go back to a finished step';

const _search = SampleText(th: 'ค้นหาเที่ยวบิน', en: 'Search');
const _seats = SampleText(th: 'เลือกที่นั่ง', en: 'Seats');
const _passengers = SampleText(th: 'ผู้โดยสาร', en: 'Passengers');
const _ticket = SampleText(th: 'ออกตั๋ว', en: 'Ticket');
const _continue = SampleText(th: 'ต่อไป', en: 'Continue');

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

Widget _addressScene(BuildContext context) => _card(
  context,
  child: StratumSteps(
    style: StratumStepStyle.icon,
    steps: [
      StratumStep(
        title: _cart.of(context),
        icon: const Icon(PhosphorIconsRegular.shoppingCart),
        status: StratumStepStatus.completed,
      ),
      StratumStep(
        title: _address.of(context),
        description: _feedbackProblem,
        icon: const Icon(PhosphorIconsRegular.mapPin),
        status: StratumStepStatus.current,
        feedbackState: FeedbackState.warning,
      ),
      StratumStep(
        title: _payment.of(context),
        icon: const Icon(PhosphorIconsRegular.creditCard),
      ),
    ],
  ),
);

/// A flight booking whose finished steps take a press that returns the flow to
/// them; the current step holds a control that moves it on.
class _RevisitFlow extends StatefulWidget {
  const _RevisitFlow();

  @override
  State<_RevisitFlow> createState() => _RevisitFlowState();
}

class _RevisitFlowState extends State<_RevisitFlow> {
  static const _titles = [_search, _seats, _passengers, _ticket];

  final _continueFocus = FocusNode(canRequestFocus: false, skipTraversal: true);

  int _current = 2;

  @override
  void dispose() {
    _continueFocus.dispose();
    super.dispose();
  }

  /// Makes step [index] current and moves keyboard focus to its Continue
  /// button, since the control that took the press leaves the tree.
  void _moveTo(int index) {
    setState(() => _current = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _continueFocus.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) => StratumSteps(
    steps: [
      for (var index = 0; index < _titles.length; index++)
        StratumStep(
          title: _titles[index].of(context),
          status: _statusAt(index, _current + 1, disable: false),
          onPressed: index < _current ? () => _moveTo(index) : null,
          content: index == _current && index < _titles.length - 1
              ? Focus(
                  focusNode: _continueFocus,
                  child: StratumIconButton(
                    icon: PhosphorIconsRegular.arrowRight,
                    semanticLabel: _continue.of(context),
                    onPressed: () => _moveTo(_current + 1),
                  ),
                )
              : null,
        ),
    ],
  );
}

Widget _revisitScene(BuildContext context) =>
    _card(context, child: const _RevisitFlow());

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _checkoutScenario, scene: _checkoutScene),
    ExampleScenario(name: _trackingScenario, scene: _trackingScene),
    ExampleScenario(name: _signupScenario, scene: _signupScene),
    ExampleScenario(name: _addressScenario, scene: _addressScene),
    ExampleScenario(name: _revisitScenario, scene: _revisitScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
