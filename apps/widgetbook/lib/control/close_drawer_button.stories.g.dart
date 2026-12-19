// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'close_drawer_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCloseDrawerButton, StoryArgs<StratumCloseDrawerButton>>;
typedef _Scenario = StratumCloseDrawerButtonScenario;
typedef _Defaults = StratumCloseDrawerButtonDefaults;
typedef _Story = StratumCloseDrawerButtonStory;
typedef _Args = CloseDrawerButtonKnobsArgs;
final StratumCloseDrawerButtonComponent =
    Component<StratumCloseDrawerButton, StoryArgs<StratumCloseDrawerButton>>(
      name: componentMeta.name ?? 'StratumCloseDrawerButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Collapses a side drawer back into the screen edge it came from.

Draws the Figma CloseDrawerButton: a double caret in the medium
IconButton box, in one of three [StratumButtonStyle]s. The caret points
toward [edge], so `end` draws it pointing right under left-to-right text,
and the caret mirrors under right-to-left text. It keeps the primary
icon color at rest, hovered, and pressed; hover and press change only the
box, over the style's hover or press fill and its bevel. A boxed style
draws an 8 px space on the end side; the `ghost` style draws none. A tap,
Enter, or Space runs [onPressed]; the drawer owns Escape.

## Use when

- A side drawer collapses back to the screen edge and needs an
  always-visible control to do it

## Don't use when

- The surface is a floating panel, sheet, or overlay; use
  [StratumCloseButton] instead
- The surface is a modal dialog with a header; use
  [StratumModalCloseButton] instead

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states; name the drawer, such as
  "Collapse filters", since no text shows
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled; [tooltip] replaces the text, and an
  empty one shows none
- Keeps its drawn size at any text scale, since it holds no text
- Binds no key: the drawer returns focus to the control that opened it
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCloseDrawerButtonScenario =
    Scenario<StratumCloseDrawerButton, CloseDrawerButtonKnobsArgs>;
typedef StratumCloseDrawerButtonDefaults =
    Defaults<StratumCloseDrawerButton, CloseDrawerButtonKnobsArgs>;

class StratumCloseDrawerButtonStory
    extends Story<StratumCloseDrawerButton, CloseDrawerButtonKnobsArgs> {
  StratumCloseDrawerButtonStory({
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

class CloseDrawerButtonKnobsArgs extends StoryArgs<StratumCloseDrawerButton> {
  CloseDrawerButtonKnobsArgs({
    Arg<String>? semanticLabel,
    Arg<StratumDrawerEdge>? edge,
    required Arg<Preset<String>> tooltip,
    Arg<StratumButtonStyle>? style,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Collapse filters'),
       )!,
       this.edgeArg = $initArg(
         'edge',
         edge,
         EnumArg<StratumDrawerEdge>(
           StratumDrawerEdge.end,
           values: StratumDrawerEdge.values,
         ),
       )!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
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

  CloseDrawerButtonKnobsArgs.fixed({
    String semanticLabel = 'Collapse filters',
    StratumDrawerEdge edge = StratumDrawerEdge.end,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.edgeArg = $initArg('edge', Arg.fixed(edge), null)!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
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

  final Arg<String> semanticLabelArg;

  final Arg<StratumDrawerEdge> edgeArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  String get semanticLabel => semanticLabelArg.value;

  StratumDrawerEdge get edge => edgeArg.value;

  Preset<String> get tooltip => tooltipArg.value;

  StratumButtonStyle get style => styleArg.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    edgeArg,
    tooltipArg,
    styleArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
