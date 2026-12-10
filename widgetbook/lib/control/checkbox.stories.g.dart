// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'checkbox.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumCheckbox, StoryArgs<StratumCheckbox>>;
typedef _Scenario = StratumCheckboxScenario;
typedef _Defaults = StratumCheckboxDefaults;
typedef _Story = StratumCheckboxStory;
typedef _Args = CheckboxKnobsArgs;
final StratumCheckboxComponent =
    Component<StratumCheckbox, StoryArgs<StratumCheckbox>>(
      name: componentMeta.name ?? 'StratumCheckbox',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person tick one option on, off, or partly on, with no label of
its own, for table cells, data grids, and custom option layouts.

Draws the Figma Checkbox: one of two [StratumFieldStyle]s at the three
sizes [StratumCheckboxMetrics] holds. A widget size the three lack takes
the nearest step. A tap, Enter, or Space calls [onChanged] through the tap
surface of [StratumInkWell], which brings the focus ring and a target
grown to the platform minimum around the drawn box; the box itself keeps
its Figma size.

## Use when

- A table cell, data grid, or toolbar row needs a tick box and the row
  itself names the option
- A custom option layout needs the box alone

## Don't use when

- The option needs a visible text label; use [StratumLeftCheckbox] or
  [StratumRightCheckbox] instead
- Several options answer one question, or the setting applies at once; use
  [StratumCheckboxGroup] or [StratumToggle] instead

## Accessibility

- Reads [semanticLabel] as the name of its one node, with checked,
  unchecked, or mixed, and enabled or not; give the option in words, such
  as "Select Invoice 42", since no text shows
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true
- Keeps its drawn size at any text scale, since it holds no text
- Honors reduced motion by showing the end look of a change at once''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCheckboxScenario = Scenario<StratumCheckbox, CheckboxKnobsArgs>;
typedef StratumCheckboxDefaults = Defaults<StratumCheckbox, CheckboxKnobsArgs>;

class StratumCheckboxStory extends Story<StratumCheckbox, CheckboxKnobsArgs> {
  StratumCheckboxStory({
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

class CheckboxKnobsArgs extends StoryArgs<StratumCheckbox> {
  CheckboxKnobsArgs({
    Arg<bool?>? value,
    Arg<String>? semanticLabel,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumCheckboxCustomStyle>> customStyle,
    required Arg<Preset<StratumCheckboxMetrics>> metrics,
  }) : this.valueArg = $initArg('value', value, NullableBoolArg(false))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Select Invoice 42'),
       )!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumFieldStyle>(
           StratumFieldStyle.outline,
           values: StratumFieldStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  CheckboxKnobsArgs.fixed({
    bool? value = false,
    String semanticLabel = 'Select Invoice 42',
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumCheckboxCustomStyle> customStyle,
    required Preset<StratumCheckboxMetrics> metrics,
  }) : this.valueArg = $initArg(
         'value',
         value == null ? null : Arg.fixed(value),
         null,
       ),
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState == null ? null : Arg.fixed(feedbackState),
         null,
       ),
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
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
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<bool?>? valueArg;

  final Arg<String> semanticLabelArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumCheckboxCustomStyle>> customStyleArg;

  final Arg<Preset<StratumCheckboxMetrics>> metricsArg;

  bool? get value => valueArg?.value;

  String get semanticLabel => semanticLabelArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumCheckboxCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumCheckboxMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    semanticLabelArg,
    feedbackStateArg,
    styleArg,
    sizeArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
