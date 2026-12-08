// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'steps.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumSteps, StoryArgs<StratumSteps>>;
typedef _Scenario = StratumStepsScenario;
typedef _Defaults = StratumStepsDefaults;
typedef _Story = StratumStepsStory;
typedef _Args = StepsKnobsArgs;
final StratumStepsComponent = Component<StratumSteps, StoryArgs<StratumSteps>>(
  name: componentMeta.name ?? 'StratumSteps',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Lays [StratumStep]s out along one axis, a mark for each and a connector
between neighboring marks.

Also called: Stepper, Progress steps.

[Axis.horizontal] puts the steps side by side in columns of equal width,
the mark of each above its title, and fills the width it is given; each
column needs at least the mark's side, and the connector takes the rest.
[Axis.vertical] stacks the steps with the connector running down the mark
column. Both axes need a bounded width, so neither can sit in a horizontal
scroll view or directly in a row child. A connector joins two marks only:
the last step has none after it.

A screen reader reads the steps as a list and each step as one item, such
as "Step 2 of 4, Shipping, current"; a step with `onPressed` reads as a
button with that label and takes focus, and one without adds no tab stop.

[customSize] sets the side of every mark; the title text, connector, and
gaps take the size step that side picks, as for any custom size, and a
bad value reads as unset. With a [style], only the size steps that draw it
compete, so the step is the largest of them whose mark fits [customSize],
else the smallest. It sets no width: an app-wide width still applies.

Switching [axis] changes nothing else: the same [steps] draw on either
axis.

## Use when

- Showing where the user is in a short, ordered flow, such as a checkout

## Don't use when

- The flow has no fixed order; use tabs or a list instead''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumStepsScenario = Scenario<StratumSteps, StepsKnobsArgs>;
typedef StratumStepsDefaults = Defaults<StratumSteps, StepsKnobsArgs>;

class StratumStepsStory extends Story<StratumSteps, StepsKnobsArgs> {
  StratumStepsStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class StepsKnobsArgs extends StoryArgs<StratumSteps> {
  StepsKnobsArgs({
    Arg<Axis>? axis,
    Arg<bool>? colored,
    Arg<int>? steps,
    Arg<StratumStepStyle?>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    required Arg<Preset<WidgetStyle>> customStyle,
    Arg<int>? currentStep,
    Arg<bool>? disableAfterCurrent,
    Arg<String>? title,
    Arg<bool>? showSubtitle,
    Arg<String>? subtitle,
    Arg<bool>? showDescription,
    Arg<String>? description,
    Arg<bool>? showIcon,
    Arg<bool>? loading,
    Arg<FeedbackState?>? feedbackState,
    Arg<bool>? showContent,
    Arg<bool>? pressable,
  }) : this.axisArg = $initArg(
         'axis',
         axis,
         EnumArg<Axis>(Axis.horizontal, values: Axis.values),
       )!,
       this.coloredArg = $initArg('colored', colored, BoolArg(true))!,
       this.stepsArg = $initArg('steps', steps, IntArg(3))!,
       this.styleArg = $initArg(
         'style',
         style,
         NullableEnumArg<StratumStepStyle>(
           null,
           values: StratumStepStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.currentStepArg = $initArg('currentStep', currentStep, IntArg(2))!,
       this.disableAfterCurrentArg = $initArg(
         'disableAfterCurrent',
         disableAfterCurrent,
         BoolArg(false),
       )!,
       this.titleArg = $initArg('title', title, StringArg('Title'))!,
       this.showSubtitleArg = $initArg(
         'showSubtitle',
         showSubtitle,
         BoolArg(false),
       )!,
       this.subtitleArg = $initArg(
         'subtitle',
         subtitle,
         StringArg('Subtitle'),
       )!,
       this.showDescriptionArg = $initArg(
         'showDescription',
         showDescription,
         BoolArg(true),
       )!,
       this.descriptionArg = $initArg(
         'description',
         description,
         StringArg('Description'),
       )!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(false))!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!,
       this.showContentArg = $initArg(
         'showContent',
         showContent,
         BoolArg(false),
       )!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(false))!;

  StepsKnobsArgs.fixed({
    Axis axis = Axis.horizontal,
    bool colored = true,
    int steps = 3,
    StratumStepStyle? style = null,
    WidgetSize? size = null,
    required Preset<double> customSize,
    required Preset<WidgetStyle> customStyle,
    int currentStep = 2,
    bool disableAfterCurrent = false,
    String title = 'Title',
    bool showSubtitle = false,
    String subtitle = 'Subtitle',
    bool showDescription = true,
    String description = 'Description',
    bool showIcon = false,
    bool loading = false,
    FeedbackState? feedbackState = null,
    bool showContent = false,
    bool pressable = false,
  }) : this.axisArg = $initArg('axis', Arg.fixed(axis), null)!,
       this.coloredArg = $initArg('colored', Arg.fixed(colored), null)!,
       this.stepsArg = $initArg('steps', Arg.fixed(steps), null)!,
       this.styleArg = $initArg(
         'style',
         style == null ? null : Arg.fixed(style),
         null,
       ),
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.currentStepArg = $initArg(
         'currentStep',
         Arg.fixed(currentStep),
         null,
       )!,
       this.disableAfterCurrentArg = $initArg(
         'disableAfterCurrent',
         Arg.fixed(disableAfterCurrent),
         null,
       )!,
       this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.showSubtitleArg = $initArg(
         'showSubtitle',
         Arg.fixed(showSubtitle),
         null,
       )!,
       this.subtitleArg = $initArg('subtitle', Arg.fixed(subtitle), null)!,
       this.showDescriptionArg = $initArg(
         'showDescription',
         Arg.fixed(showDescription),
         null,
       )!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState == null ? null : Arg.fixed(feedbackState),
         null,
       ),
       this.showContentArg = $initArg(
         'showContent',
         Arg.fixed(showContent),
         null,
       )!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!;

  final Arg<Axis> axisArg;

  final Arg<bool> coloredArg;

  final Arg<int> stepsArg;

  final Arg<StratumStepStyle?>? styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<int> currentStepArg;

  final Arg<bool> disableAfterCurrentArg;

  final Arg<String> titleArg;

  final Arg<bool> showSubtitleArg;

  final Arg<String> subtitleArg;

  final Arg<bool> showDescriptionArg;

  final Arg<String> descriptionArg;

  final Arg<bool> showIconArg;

  final Arg<bool> loadingArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<bool> showContentArg;

  final Arg<bool> pressableArg;

  Axis get axis => axisArg.value;

  bool get colored => coloredArg.value;

  int get steps => stepsArg.value;

  StratumStepStyle? get style => styleArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  int get currentStep => currentStepArg.value;

  bool get disableAfterCurrent => disableAfterCurrentArg.value;

  String get title => titleArg.value;

  bool get showSubtitle => showSubtitleArg.value;

  String get subtitle => subtitleArg.value;

  bool get showDescription => showDescriptionArg.value;

  String get description => descriptionArg.value;

  bool get showIcon => showIconArg.value;

  bool get loading => loadingArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  bool get showContent => showContentArg.value;

  bool get pressable => pressableArg.value;

  @override
  List<Arg?> get list => [
    axisArg,
    coloredArg,
    stepsArg,
    styleArg,
    sizeArg,
    customSizeArg,
    customStyleArg,
    currentStepArg,
    disableAfterCurrentArg,
    titleArg,
    showSubtitleArg,
    subtitleArg,
    showDescriptionArg,
    descriptionArg,
    showIconArg,
    loadingArg,
    feedbackStateArg,
    showContentArg,
    pressableArg,
  ];
}
