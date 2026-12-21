// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'back_forward_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumBackForwardButton, StoryArgs<StratumBackForwardButton>>;
typedef _Scenario = StratumBackForwardButtonScenario;
typedef _Defaults = StratumBackForwardButtonDefaults;
typedef _Story = StratumBackForwardButtonStory;
typedef _Args = BackForwardButtonKnobsArgs;
final StratumBackForwardButtonComponent =
    Component<StratumBackForwardButton, StoryArgs<StratumBackForwardButton>>(
      name: componentMeta.name ?? 'StratumBackForwardButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Steps through ordered content one item at a time, with a previous part and
a next part joined as one pair.

Draws the Figma BackForwardButton: two medium IconButton boxes, a left
caret and a right caret, in one of three [StratumButtonStyle]s. The previous
part rounds its start corners and the next part its end corners; the
`outline` style shows the two 1 px borders meeting as a divider. Under
right-to-left text the previous part moves to the right and both carets
mirror. Each part has its own tap surface, so it shows its own hover and
press look, focus ring, and Tab stop. A part whose callback is null, as at
the first or last item, draws at half opacity in its place and size, takes
no Tab stop, and reads as a disabled button. A boxed style draws an 8 px
space on the end side; the `ghost` style draws none. A forced `state`
shows on both parts.

## Use when

- A carousel, paged view, or calendar lets the user move both backward and
  forward

## Don't use when

- The user only returns to the previous step of a flow; use
  [StratumBackButton] instead

## Accessibility

- Reads two button nodes, the previous part named by
  [previousSemanticLabel] and the next part by [nextSemanticLabel], each
  with its enabled, disabled, and focused states; name where each goes,
  such as "Previous month", since no text shows
- Holds two Tab stops, previous then next; a part whose callback is null
  takes no stop and stays announced as unavailable, so the pair keeps its
  place
- Grows each part's target to the platform minimum away from the other
  part, so a tap in a drawn box always runs that part; under a bar that
  keeps hit-only controls, the pair keeps its drawn size and each target
  grows past its outer edges instead
- Keeps its drawn size at any text scale, since it holds no text
- Shows each part's name as its own tooltip on a pointer rest, keyboard
  focus, or a long press, even while that part is disabled; one tooltip
  shows at a time. [previousTooltip] and [nextTooltip] replace the text of
  their part, and an empty one turns only that part's tooltip off
- Binds no key but Enter and Space; the view it steps through owns Escape,
  and while a tooltip shows the first Escape closes only the tooltip
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBackForwardButtonScenario =
    Scenario<StratumBackForwardButton, BackForwardButtonKnobsArgs>;
typedef StratumBackForwardButtonDefaults =
    Defaults<StratumBackForwardButton, BackForwardButtonKnobsArgs>;

class StratumBackForwardButtonStory
    extends Story<StratumBackForwardButton, BackForwardButtonKnobsArgs> {
  StratumBackForwardButtonStory({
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

class BackForwardButtonKnobsArgs extends StoryArgs<StratumBackForwardButton> {
  BackForwardButtonKnobsArgs({
    Arg<String>? previousSemanticLabel,
    Arg<String>? nextSemanticLabel,
    required Arg<Preset<String>> previousTooltip,
    required Arg<Preset<String>> nextTooltip,
    Arg<StratumButtonStyle>? style,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.previousSemanticLabelArg = $initArg(
         'previousSemanticLabel',
         previousSemanticLabel,
         StringArg('Previous month'),
       )!,
       this.nextSemanticLabelArg = $initArg(
         'nextSemanticLabel',
         nextSemanticLabel,
         StringArg('Next month'),
       )!,
       this.previousTooltipArg = $initArg(
         'previousTooltip',
         previousTooltip,
         null,
       )!,
       this.nextTooltipArg = $initArg('nextTooltip', nextTooltip, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumButtonStyle>(
           StratumButtonStyle.ghost,
           values: StratumButtonStyle.values,
         ),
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

  BackForwardButtonKnobsArgs.fixed({
    String previousSemanticLabel = 'Previous month',
    String nextSemanticLabel = 'Next month',
    required Preset<String> previousTooltip,
    required Preset<String> nextTooltip,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
  }) : this.previousSemanticLabelArg = $initArg(
         'previousSemanticLabel',
         Arg.fixed(previousSemanticLabel),
         null,
       )!,
       this.nextSemanticLabelArg = $initArg(
         'nextSemanticLabel',
         Arg.fixed(nextSemanticLabel),
         null,
       )!,
       this.previousTooltipArg = $initArg(
         'previousTooltip',
         Arg.fixed(previousTooltip),
         null,
       )!,
       this.nextTooltipArg = $initArg(
         'nextTooltip',
         Arg.fixed(nextTooltip),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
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

  final Arg<String> previousSemanticLabelArg;

  final Arg<String> nextSemanticLabelArg;

  final Arg<Preset<String>> previousTooltipArg;

  final Arg<Preset<String>> nextTooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  String get previousSemanticLabel => previousSemanticLabelArg.value;

  String get nextSemanticLabel => nextSemanticLabelArg.value;

  Preset<String> get previousTooltip => previousTooltipArg.value;

  Preset<String> get nextTooltip => nextTooltipArg.value;

  StratumButtonStyle get style => styleArg.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    previousSemanticLabelArg,
    nextSemanticLabelArg,
    previousTooltipArg,
    nextTooltipArg,
    styleArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
