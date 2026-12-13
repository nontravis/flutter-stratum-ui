// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'sort_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumSortButton, StoryArgs<StratumSortButton>>;
typedef _Scenario = StratumSortButtonScenario;
typedef _Defaults = StratumSortButtonDefaults;
typedef _Story = StratumSortButtonStory;
typedef _Args = SortButtonKnobsArgs;
final StratumSortButtonComponent =
    Component<StratumSortButton, StoryArgs<StratumSortButton>>(
      name: componentMeta.name ?? 'StratumSortButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Opens the options that reorder a list or grid, and marks when its order
differs from the default.

Draws the Figma SortButton: an ascending-sort glyph in the IconButton box
at small, medium, or large, in the `ghost`, `outline`, or `shaded` style.
The glyph is pale at rest and darkens while hovered, pressed, or while
[count] is above 0. A positive [count] draws a small blue [StratumCounter]
at the top end corner of the box, which mirrors under right-to-left text;
the box keeps its size at any count, and a count past the counter's
maximum shows its capped text. A [count] of 0 or less draws no counter. A
boxed style draws an 8 px space on the leading side, and on the trailing
side when asked; the `ghost` style draws none. A tap, Enter, or Space runs
[onPressed].

The button opens nothing itself: [onPressed] shows the options.

## Use when

- A list or grid offers several sort criteria the user chooses among
- The chosen order must stay visible after the options close

## Don't use when

- The action narrows the results rather than reorders them; use
  [StratumFilterButton] instead
- Only one order exists; draw no button

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states, and a [count] above 0 as the
  node's value; name the current order, such as "Sort, newest first",
  since the marker alone does not say which order is on
- Adds no node for the counter: the number is the value of the button
- Shows [semanticLabel] as its tooltip, never the count, on a pointer
  rest, keyboard focus, or a long press, even while disabled; [tooltip]
  replaces the text, and an empty one shows none
- Keeps its drawn size and the counter's rect at any text scale, since it
  holds no text that scales
- Binds no key but Enter and Space; the screen that opens the options moves
  focus into them
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSortButtonScenario =
    Scenario<StratumSortButton, SortButtonKnobsArgs>;
typedef StratumSortButtonDefaults =
    Defaults<StratumSortButton, SortButtonKnobsArgs>;

class StratumSortButtonStory
    extends Story<StratumSortButton, SortButtonKnobsArgs> {
  StratumSortButtonStory({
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

class SortButtonKnobsArgs extends StoryArgs<StratumSortButton> {
  SortButtonKnobsArgs({
    Arg<String>? semanticLabel,
    Arg<int>? count,
    Arg<bool>? showLeadingSpace,
    Arg<bool>? showTrailingSpace,
    required Arg<Preset<String>> tooltip,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Sort'),
       )!,
       this.countArg = $initArg('count', count, IntArg(3))!,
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

  SortButtonKnobsArgs.fixed({
    String semanticLabel = 'Sort',
    int count = 3,
    bool showLeadingSpace = true,
    bool showTrailingSpace = false,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    WidgetSize? size = null,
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
       this.countArg = $initArg('count', Arg.fixed(count), null)!,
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

  final Arg<String> semanticLabelArg;

  final Arg<int> countArg;

  final Arg<bool> showLeadingSpaceArg;

  final Arg<bool> showTrailingSpaceArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  String get semanticLabel => semanticLabelArg.value;

  int get count => countArg.value;

  bool get showLeadingSpace => showLeadingSpaceArg.value;

  bool get showTrailingSpace => showTrailingSpaceArg.value;

  Preset<String> get tooltip => tooltipArg.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    countArg,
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
