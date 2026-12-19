// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'toggle.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumToggle, StoryArgs<StratumToggle>>;
typedef _Scenario = StratumToggleScenario;
typedef _Defaults = StratumToggleDefaults;
typedef _Story = StratumToggleStory;
typedef _Args = ToggleKnobsArgs;
final StratumToggleComponent =
    Component<StratumToggle, StoryArgs<StratumToggle>>(
      name: componentMeta.name ?? 'StratumToggle',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person turn one setting on or off at once, with no label of its
own, for table columns of flags and custom setting layouts.

Also called: Switch.

Draws the Figma Toggle: one of two [StratumFieldStyle]s at the three sizes
[StratumToggleMetrics] holds. A widget size the three lack takes the
nearest step. A tap, Enter, or Space calls [onChanged] through the tap
surface of [StratumInkWell], which brings the focus ring and a target
grown to the platform minimum around the drawn track; the track itself
keeps its Figma size. A horizontal drag from anywhere on the toggle moves
the knob with the pointer, and on release calls [onChanged] with the side
the knob rests past half the track, only when that side differs from
[value]. While [loading] it draws the spinner arc in place of the knob and
refuses activation, keeping [value] for when loading ends.

## Use when

- A section heading or table column already names the setting, such as a
  column of feature flags

## Don't use when

- The setting needs its own label, description, or error message; use
  [StratumLeftToggle] or [StratumRightToggle] instead
- Several related settings share one heading; use a group of toggles
  instead
- The choice applies only after the user submits a form; use
  [StratumCheckbox] instead

## Accessibility

- Reads [semanticLabel] as the name of its one node, as a switch that is
  on or off, and enabled or not; give the setting in words, such as "Dark
  mode", since no text shows
- Reads [loadingLabel] as its value while [loading], else [mixedLabel] as
  its value while [value] is null; each takes the built-in "Saving" or
  "Partly on" in English or Thai when null
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true; a loading toggle keeps its Tab
  stop and ignores Enter and Space
- Keeps its drawn size at any text scale, since it holds no text
- Offers a tap, Enter, or Space as the alternative to the knob drag
- Honors reduced motion by showing the end look of a change at once, on
  release of a drag too, and holding the spinner arc still''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumToggleScenario = Scenario<StratumToggle, ToggleKnobsArgs>;
typedef StratumToggleDefaults = Defaults<StratumToggle, ToggleKnobsArgs>;

class StratumToggleStory extends Story<StratumToggle, ToggleKnobsArgs> {
  StratumToggleStory({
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

class ToggleKnobsArgs extends StoryArgs<StratumToggle> {
  ToggleKnobsArgs({
    Arg<bool?>? value,
    Arg<String>? semanticLabel,
    required Arg<Preset<String>> mixedLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumToggleCustomStyle>> customStyle,
    required Arg<Preset<StratumToggleMetrics>> metrics,
  }) : this.valueArg = $initArg('value', value, NullableBoolArg(false))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Dark mode'),
       )!,
       this.mixedLabelArg = $initArg('mixedLabel', mixedLabel, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  ToggleKnobsArgs.fixed({
    bool? value = false,
    String semanticLabel = 'Dark mode',
    required Preset<String> mixedLabel,
    required Preset<String> loadingLabel,
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumToggleCustomStyle> customStyle,
    required Preset<StratumToggleMetrics> metrics,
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
       this.mixedLabelArg = $initArg(
         'mixedLabel',
         Arg.fixed(mixedLabel),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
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
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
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

  final Arg<Preset<String>> mixedLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumToggleCustomStyle>> customStyleArg;

  final Arg<Preset<StratumToggleMetrics>> metricsArg;

  bool? get value => valueArg?.value;

  String get semanticLabel => semanticLabelArg.value;

  Preset<String> get mixedLabel => mixedLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumToggleCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumToggleMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    semanticLabelArg,
    mixedLabelArg,
    loadingLabelArg,
    feedbackStateArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
