// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'close_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCloseButton, StoryArgs<StratumCloseButton>>;
typedef _Scenario = StratumCloseButtonScenario;
typedef _Defaults = StratumCloseButtonDefaults;
typedef _Story = StratumCloseButtonStory;
typedef _Args = CloseButtonKnobsArgs;
final StratumCloseButtonComponent =
    Component<StratumCloseButton, StoryArgs<StratumCloseButton>>(
      name: componentMeta.name ?? 'StratumCloseButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Dismisses a floating surface when the user chooses to exit, such as a
bottom sheet, a toast, or a full-screen overlay. Closing saves or confirms
nothing.

Draws the Figma CloseButton: the X glyph in the medium IconButton box, or
in the 24 px tiny one, in one of four [StratumButtonStyle]s. A widget size
the two lack takes the nearer one, the smaller on a tie. The glyph is pale
at rest and darker while hovered or pressed, over the style's hover or press
fill and its bevel. A boxed style draws an 8 px space on the leading side,
and on the trailing side when asked; the `ghost` style draws none. A tap,
Enter, or Space runs [onPressed]; the surface the button sits in owns
Escape.

A `customSize` sets the box side over the size and draws with the medium
step's glyph and radius.

## Use when

- A filter panel, media viewer, or video overlay needs an always-visible
  way out

## Don't use when

- The surface is a modal dialog with a header; use
  [StratumModalCloseButton] instead
- The user returns to the previous step of a flow; use
  [StratumBackButton] instead
- A side drawer collapses to the screen edge; use
  [StratumCloseDrawerButton] instead
- The press removes an item and its data; use
  [StratumDeleteButton] instead

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states; name what it closes, such as
  "Close filters", since no text shows
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled; [tooltip] replaces the text, and an
  empty one shows none
- Keeps its drawn size at any text scale, since it holds no text
- Grows the target to the platform minimum around the medium box; the tiny
  box is its own 24 px target
- Binds no key: the surface it sits in returns focus to the control that
  opened it
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCloseButtonScenario =
    Scenario<StratumCloseButton, CloseButtonKnobsArgs>;
typedef StratumCloseButtonDefaults =
    Defaults<StratumCloseButton, CloseButtonKnobsArgs>;

class StratumCloseButtonStory
    extends Story<StratumCloseButton, CloseButtonKnobsArgs> {
  StratumCloseButtonStory({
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

class CloseButtonKnobsArgs extends StoryArgs<StratumCloseButton> {
  CloseButtonKnobsArgs({
    Arg<String>? semanticLabel,
    Arg<bool>? showLeadingSpace,
    Arg<bool>? showTrailingSpace,
    required Arg<Preset<String>> tooltip,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Close filters'),
       )!,
       this.showLeadingSpaceArg = $initArg(
         'showLeadingSpace',
         showLeadingSpace,
         BoolArg(true),
       )!,
       this.showTrailingSpaceArg = $initArg(
         'showTrailingSpace',
         showTrailingSpace,
         BoolArg(false),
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
       this.sizeArg = $initArg(
         'size',
         size,
         EnumArg<WidgetSize>(WidgetSize.medium, values: WidgetSize.values),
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

  CloseButtonKnobsArgs.fixed({
    String semanticLabel = 'Close filters',
    bool showLeadingSpace = true,
    bool showTrailingSpace = false,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    WidgetSize size = WidgetSize.medium,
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
       this.showLeadingSpaceArg = $initArg(
         'showLeadingSpace',
         Arg.fixed(showLeadingSpace),
         null,
       )!,
       this.showTrailingSpaceArg = $initArg(
         'showTrailingSpace',
         Arg.fixed(showTrailingSpace),
         null,
       )!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!,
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

  final Arg<bool> showLeadingSpaceArg;

  final Arg<bool> showTrailingSpaceArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize> sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  String get semanticLabel => semanticLabelArg.value;

  bool get showLeadingSpace => showLeadingSpaceArg.value;

  bool get showTrailingSpace => showTrailingSpaceArg.value;

  Preset<String> get tooltip => tooltipArg.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize get size => sizeArg.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    showLeadingSpaceArg,
    showTrailingSpaceArg,
    tooltipArg,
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
