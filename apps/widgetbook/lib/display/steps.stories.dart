import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_steps_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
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
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'steps_knobs.dart';
import 'steps_figma_examples.dart';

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

/// The words Figma writes on every step of a variant.
const _variantTitle = SampleText(th: 'ชื่อขั้นตอน', en: 'Step title');
const _variantDescription = SampleText(
  th: 'คำอธิบายขั้นตอน',
  en: 'Step description',
);

/// The width of a horizontal and of a vertical variant, in px.
const _horizontalVariantWidth = 540.0;
const _verticalVariantWidth = 280.0;

/// A size and style pair Figma draws, with the node id of its three-step
/// variant on each axis.
final class _Look {
  const _Look(
    this.size,
    this.style, {
    required this.horizontalNode,
    required this.verticalNode,
  });

  final WidgetSize size;
  final StratumStepStyle style;
  final String horizontalNode;
  final String verticalNode;

  /// The Figma variant name on [axis]; a vertical set names its styles in the
  /// plural.
  String captionOn(Axis axis) {
    final horizontal = axis == Axis.horizontal;
    return '🕶️ style=${style.name.toUpperCase()}${horizontal ? '' : 'S'}, '
        '📐 size=${size.name.toUpperCase()}, 🔢 step=3 · '
        '${horizontal ? horizontalNode : verticalNode}';
  }
}

/// The looks Figma draws: a number or an icon in a soft disc when large, an
/// outline icon or a dot when medium or small.
const _looks = [
  _Look(
    WidgetSize.large,
    StratumStepStyle.number,
    horizontalNode: '56561:14940',
    verticalNode: '56555:12601',
  ),
  _Look(
    WidgetSize.large,
    StratumStepStyle.icon,
    horizontalNode: '56561:14946',
    verticalNode: '56561:12747',
  ),
  _Look(
    WidgetSize.medium,
    StratumStepStyle.icon,
    horizontalNode: '56561:14952',
    verticalNode: '56561:13474',
  ),
  _Look(
    WidgetSize.medium,
    StratumStepStyle.dot,
    horizontalNode: '56561:14958',
    verticalNode: '56561:13468',
  ),
  _Look(
    WidgetSize.small,
    StratumStepStyle.dot,
    horizontalNode: '56561:14964',
    verticalNode: '56561:14156',
  ),
  _Look(
    WidgetSize.small,
    StratumStepStyle.icon,
    horizontalNode: '56561:14970',
    verticalNode: '56561:14162',
  ),
];

/// The three steps of a variant: the first current, the others to come.
List<StratumStep> _variantSteps(BuildContext context) => [
  for (var index = 0; index < 3; index++)
    StratumStep(
      title: _variantTitle.of(context),
      status: index == 0
          ? StratumStepStatus.current
          : StratumStepStatus.incomplete,
      description: _variantDescription.of(context),
      icon: const Icon(PhosphorIconsRegular.chatCircleText),
    ),
];

/// The Variants story: every size and style on each axis.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final axis in Axis.values)
      VariantSection(
        title: 'axis: ${axis.name}',
        cells: [
          for (final look in _looks)
            VariantCell(
              caption: look.captionOn(axis),
              child: FigmaFrame(
                width: axis == Axis.horizontal
                    ? _horizontalVariantWidth
                    : _verticalVariantWidth,
                child: Builder(
                  builder: (context) => StratumSteps(
                    axis: axis,
                    size: look.size,
                    style: look.style,
                    steps: _variantSteps(context),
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
  scenarios: [ExampleGalleryScenario(examples: stepsExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
