// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'radio.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumRadio, StoryArgs<StratumRadio>>;
typedef _Scenario<T> = StratumRadioScenario<T>;
typedef _Defaults = StratumRadioDefaults;
typedef _Story<T> = StratumRadioStory<T>;
typedef _Args<T> = RadioKnobsArgs<T>;
final StratumRadioComponent = Component<StratumRadio, StoryArgs<StratumRadio>>(
  name: componentMeta.name ?? 'StratumRadio',
  path: componentMeta.path ?? 'control',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Lets a person pick one option of a single-choice question, with no label
of its own, for table cells, tight inline rows, and custom option layouts.

Draws the Figma Radio: one of two [StratumFieldStyle]s at the three sizes
[StratumRadioMetrics] holds. A widget size the three lack takes the
nearest step. It holds no selection of its own: it reads the group value
and reports a pick through the [StratumRadioGroup] or the Flutter
[RadioGroup] of the same value type above it, which also gives the arrow
keys, the roving Tab stop, and the group semantics. A tap or Space calls
the group's `onChanged` through the tap surface of [StratumInkWell], which
brings the focus ring and a target grown to the platform minimum around the
drawn circle; the circle itself keeps its Figma size.

## Use when

- A table cell, data grid, or tight inline row needs a radio and the row
  itself names the option
- A custom option layout needs the circle alone

## Don't use when

- The option needs a visible text label; use [StratumLeftRadio] or
  [StratumRightRadio] instead
- Several options answer one question with labels, descriptions, or an
  error line; use [StratumRadioGroup] instead

## Accessibility

- Reads [semanticLabel] as the name of its one node, with selected or not
  in a mutually exclusive group, and enabled or not; give the option in
  words, such as "Express shipping", since no text shows
- Tab enters the group on the selected radio, else the first enabled one;
  the arrow keys move the selection to the next or previous enabled radio,
  wrapping at the ends; Space selects the focused radio
- Reads as not enabled and takes no input and no Tab stop while [disabled]
  is true
- Keeps its drawn size at any text scale, since it holds no text
- Honors reduced motion by showing the end look of a change at once''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumRadioScenario<T> = Scenario<StratumRadio<T>, RadioKnobsArgs<T>>;
typedef StratumRadioDefaults = Defaults<StratumRadio, RadioKnobsArgs>;

class StratumRadioStory<T> extends Story<StratumRadio<T>, RadioKnobsArgs<T>> {
  StratumRadioStory({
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

class RadioKnobsArgs<T> extends StoryArgs<StratumRadio<T>> {
  RadioKnobsArgs({
    Arg<String>? value,
    Arg<String>? semanticLabel,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumRadioCustomStyle>> customStyle,
    required Arg<Preset<StratumRadioMetrics>> metrics,
    Arg<bool>? selected,
  }) : this.valueArg = $initArg('value', value, StringArg('express'))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Express shipping'),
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
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.selectedArg = $initArg('selected', selected, BoolArg(false))!;

  RadioKnobsArgs.fixed({
    String value = 'express',
    String semanticLabel = 'Express shipping',
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumRadioCustomStyle> customStyle,
    required Preset<StratumRadioMetrics> metrics,
    bool selected = false,
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.selectedArg = $initArg('selected', Arg.fixed(selected), null)!;

  final Arg<String> valueArg;

  final Arg<String> semanticLabelArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumRadioCustomStyle>> customStyleArg;

  final Arg<Preset<StratumRadioMetrics>> metricsArg;

  final Arg<bool> selectedArg;

  String get value => valueArg.value;

  String get semanticLabel => semanticLabelArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumRadioCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumRadioMetrics> get metrics => metricsArg.value;

  bool get selected => selectedArg.value;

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
    selectedArg,
  ];
}
