// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'icon_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumIconButton, StoryArgs<StratumIconButton>>;
typedef _Scenario = StratumIconButtonScenario;
typedef _Defaults = StratumIconButtonDefaults;
typedef _Story = StratumIconButtonStory;
typedef _Args = IconButtonKnobsArgs;
final StratumIconButtonComponent =
    Component<StratumIconButton, StoryArgs<StratumIconButton>>(
      name: componentMeta.name ?? 'StratumIconButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Performs one action shown by a glyph alone, for dense surfaces where a
text label would crowd the layout.

Draws the Figma IconButton: one of six [StratumButtonStyle]s at the
four sizes [StratumIconButtonMetrics] holds, the glyph centered. A widget
size the four lack takes the nearest step, the smaller on a tie. A hovered
button draws its style's hover fill and the inner bevel of the theme's
hover shadow level that its Figma frame binds. A tap, Enter, or Space runs
[onPressed] through the tap surface of [StratumInkWell], which brings the
focus ring, the hover and press overlay where the style paints no fill of
its own, and a target grown to the platform minimum around the drawn
size; a tiny size's 24 px box is its own target, and a box drawn under
24 px keeps the platform's.

Inside a [MediaGround], a button with no opaque fill, and every shaded one,
takes the look of the picture under it; a [customStyle] color wins, and an
opaque background there takes none of the look.

## Use when

- A standard action such as edit, delete, share, or favorite sits in a
  toolbar, a table row, or a card

## Don't use when

- The glyph could be misread, or the action is the main one on the
  screen; use [StratumButton] instead
- The action needs a glyph above a short label, or the tap opens a menu
  for the element beside it; use [StratumVerticalButton] or the
  planned DropdownButton instead
- A single emoji carries the action, as in reactions; use
  [StratumEmojiButton] instead

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states; give the exact action, such as
  "Delete comment", since no text shows
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled or [loading]; [tooltip] replaces
  the text, and an empty one shows none
- Keeps its drawn size at any text scale, since it holds no text
- While [loading], keeps its place, size, focus, and Tab stop but runs
  nothing on a tap, Enter, or Space; reads the name, then [loadingLabel]
  or the built-in loading label, or the percent once [progress] shows
- Honors reduced motion by jumping the hover and press change and
  stopping the spinner on a still frame''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumIconButtonScenario =
    Scenario<StratumIconButton, IconButtonKnobsArgs>;
typedef StratumIconButtonDefaults =
    Defaults<StratumIconButton, IconButtonKnobsArgs>;

class StratumIconButtonStory
    extends Story<StratumIconButton, IconButtonKnobsArgs> {
  StratumIconButtonStory({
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

class IconButtonKnobsArgs extends StoryArgs<StratumIconButton> {
  IconButtonKnobsArgs({
    required Arg<RequiredPreset<IconData>> icon,
    Arg<String>? semanticLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<double?>? progress,
    required Arg<Preset<String>> tooltip,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    required Arg<Preset<StratumProgressBarMetrics>> progressBarMetrics,
  }) : this.iconArg = $initArg('icon', icon, null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Delete comment'),
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.progressArg = $initArg(
         'progress',
         progress,
         NullableDoubleArg(null),
       )!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumButtonStyle>(
           StratumButtonStyle.filledBrand,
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
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         spinnerMetrics,
         null,
       )!,
       this.progressBarMetricsArg = $initArg(
         'progressBarMetrics',
         progressBarMetrics,
         null,
       )!;

  IconButtonKnobsArgs.fixed({
    required RequiredPreset<IconData> icon,
    String semanticLabel = 'Delete comment',
    required Preset<String> loadingLabel,
    double? progress = null,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.filledBrand,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    required Preset<StratumProgressBarMetrics> progressBarMetrics,
  }) : this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.progressArg = $initArg(
         'progress',
         progress == null ? null : Arg.fixed(progress),
         null,
       ),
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         Arg.fixed(spinnerMetrics),
         null,
       )!,
       this.progressBarMetricsArg = $initArg(
         'progressBarMetrics',
         Arg.fixed(progressBarMetrics),
         null,
       )!;

  final Arg<RequiredPreset<IconData>> iconArg;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<double?>? progressArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<Preset<StratumProgressBarMetrics>> progressBarMetricsArg;

  RequiredPreset<IconData> get icon => iconArg.value;

  String get semanticLabel => semanticLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  double? get progress => progressArg?.value;

  Preset<String> get tooltip => tooltipArg.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  Preset<StratumProgressBarMetrics> get progressBarMetrics =>
      progressBarMetricsArg.value;

  @override
  List<Arg?> get list => [
    iconArg,
    semanticLabelArg,
    loadingLabelArg,
    progressArg,
    tooltipArg,
    styleArg,
    sizeArg,
    customSizeArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    spinnerMetricsArg,
    progressBarMetricsArg,
  ];
}
