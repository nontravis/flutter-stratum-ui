// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'back_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumBackButton, StoryArgs<StratumBackButton>>;
typedef _Scenario = StratumBackButtonScenario;
typedef _Defaults = StratumBackButtonDefaults;
typedef _Story = StratumBackButtonStory;
typedef _Args = BackButtonKnobsArgs;
final StratumBackButtonComponent =
    Component<StratumBackButton, StoryArgs<StratumBackButton>>(
      name: componentMeta.name ?? 'StratumBackButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Moves the user one step back in a flow or screen stack, as an arrow alone
or as an arrow beside the previous page's title.

Draws the Figma BackButton: the arrow in the medium IconButton box on a
watch or a phone, and, on a tablet or a desktop with a [previousTitle], the
arrow and the title in a [StratumButton]. With no title it draws the arrow
alone at every window size. A given `windowSize` picks the layout, else
the ambient window size does. The arrow mirrors under right-to-left text.
It takes one of three [StratumButtonStyle]s; the arrow keeps the primary
icon color at rest, hovered, and pressed in both layouts, and the title
keeps the button's own label color. A boxed style draws an 8 px space on the
trailing side; the `ghost` style draws none. A tap, Enter, or Space runs
[onPressed]. A window resized across the breakpoint swaps the layout and
keeps the focus.

## Use when

- A multi-step flow, wizard, or pushed screen needs a way back to the
  previous step

## Don't use when

- The user steps both ways, as in a carousel or a paged view; use
  [StratumBackForwardButton] instead
- The press closes or dismisses an overlay; use [StratumCloseButton] or
  [StratumModalCloseButton] instead

## Accessibility

- Reads [semanticLabel] as the name of its one button node in both
  layouts, with its enabled, disabled, and focused states; name the
  destination, such as "Back to cart"
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled, when it draws the arrow alone; the
  arrow-and-title layout shows none. [tooltip] replaces the text, and an
  empty one shows none
- Wraps a long title at a larger text size and grows taller, never cutting
  it with an ellipsis; the arrow keeps its side
- Binds no key but Enter and Space; the screen or dialog it sits in owns
  Escape, and while its tooltip shows the first Escape closes only the
  tooltip
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBackButtonScenario =
    Scenario<StratumBackButton, BackButtonKnobsArgs>;
typedef StratumBackButtonDefaults =
    Defaults<StratumBackButton, BackButtonKnobsArgs>;

class StratumBackButtonStory
    extends Story<StratumBackButton, BackButtonKnobsArgs> {
  StratumBackButtonStory({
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

class BackButtonKnobsArgs extends StoryArgs<StratumBackButton> {
  BackButtonKnobsArgs({
    Arg<String>? semanticLabel,
    required Arg<Preset<String>> previousTitle,
    required Arg<Preset<String>> tooltip,
    required Arg<Preset<StratumButtonCustomStyle>> titleCustomStyle,
    Arg<WindowSize?>? windowSize,
    Arg<StratumButtonStyle>? style,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
    required Arg<Preset<StratumButtonMetrics>> titleMetrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Back to cart'),
       )!,
       this.previousTitleArg = $initArg('previousTitle', previousTitle, null)!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.titleCustomStyleArg = $initArg(
         'titleCustomStyle',
         titleCustomStyle,
         null,
       )!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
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
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.titleMetricsArg = $initArg('titleMetrics', titleMetrics, null)!;

  BackButtonKnobsArgs.fixed({
    String semanticLabel = 'Back to cart',
    required Preset<String> previousTitle,
    required Preset<String> tooltip,
    required Preset<StratumButtonCustomStyle> titleCustomStyle,
    WindowSize? windowSize = null,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
    required Preset<StratumButtonMetrics> titleMetrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.previousTitleArg = $initArg(
         'previousTitle',
         Arg.fixed(previousTitle),
         null,
       )!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
       this.titleCustomStyleArg = $initArg(
         'titleCustomStyle',
         Arg.fixed(titleCustomStyle),
         null,
       )!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.titleMetricsArg = $initArg(
         'titleMetrics',
         Arg.fixed(titleMetrics),
         null,
       )!;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<String>> previousTitleArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<Preset<StratumButtonCustomStyle>> titleCustomStyleArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  final Arg<Preset<StratumButtonMetrics>> titleMetricsArg;

  String get semanticLabel => semanticLabelArg.value;

  Preset<String> get previousTitle => previousTitleArg.value;

  Preset<String> get tooltip => tooltipArg.value;

  Preset<StratumButtonCustomStyle> get titleCustomStyle =>
      titleCustomStyleArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  StratumButtonStyle get style => styleArg.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  Preset<StratumButtonMetrics> get titleMetrics => titleMetricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    previousTitleArg,
    tooltipArg,
    titleCustomStyleArg,
    windowSizeArg,
    styleArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    titleMetricsArg,
  ];
}
