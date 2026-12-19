// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'theme_toggle_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumThemeToggleButton, StoryArgs<StratumThemeToggleButton>>;
typedef _Scenario = StratumThemeToggleButtonScenario;
typedef _Defaults = StratumThemeToggleButtonDefaults;
typedef _Story = StratumThemeToggleButtonStory;
typedef _Args = ThemeToggleButtonKnobsArgs;
final StratumThemeToggleButtonComponent =
    Component<StratumThemeToggleButton, StoryArgs<StratumThemeToggleButton>>(
      name: componentMeta.name ?? 'StratumThemeToggleButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Chooses the app's color theme: light, dark, or the system setting.

Draws the Figma ThemeToggleButton: the glyph of the current [mode], a sun
for light, a moon for dark, and a half moon with a sun for system, in the
IconButton box at small, medium, or large, in the `ghost`, `outline`, or
`shaded` style. The glyph is pale at rest and darkens while hovered or
pressed. A boxed style draws an 8 px space on the leading side; the
`ghost` style draws none. A tap, Enter, or Space calls [onChanged] with the
next mode, in the order light, dark, system, then light again.

The button holds no mode and saves nothing: it draws the [mode] the caller
passes, so the glyph changes when the caller rebuilds it with the mode
[onChanged] received, and the app keeps the choice.

## Use when

- A settings screen, preferences panel, or app header lets the user choose
  how the app looks
- The app supports all three choices: light, dark, and system

## Don't use when

- Only two choices exist; use a switch instead
- The change is temporary for one view rather than a saved choice

## Accessibility

- Reads one button node named "Theme" ("ธีม" in Thai), or [semanticLabel],
  with the current mode as its value: "Light", "Dark", or "System", each
  replaced by its own [lightModeLabel], [darkModeLabel], or
  [systemModeLabel] when set
- Shows each mode by the shape of its glyph, never by color alone
- Shows the name, never the mode, as its tooltip on a pointer rest,
  keyboard focus, or a long press, even while disabled; [tooltip] replaces
  the text and reads after the name, and an empty one shows none
- Keeps its drawn size at any text scale, since it holds no text
- Keeps keyboard focus when the caller rebuilds it with the next mode
- Binds no key but Enter and Space, and while its tooltip shows the first
  Escape closes only the tooltip
- Honors reduced motion by jumping the glyph swap and the hover and press
  change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumThemeToggleButtonScenario =
    Scenario<StratumThemeToggleButton, ThemeToggleButtonKnobsArgs>;
typedef StratumThemeToggleButtonDefaults =
    Defaults<StratumThemeToggleButton, ThemeToggleButtonKnobsArgs>;

class StratumThemeToggleButtonStory
    extends Story<StratumThemeToggleButton, ThemeToggleButtonKnobsArgs> {
  StratumThemeToggleButtonStory({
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

class ThemeToggleButtonKnobsArgs extends StoryArgs<StratumThemeToggleButton> {
  ThemeToggleButtonKnobsArgs({
    Arg<ThemeMode>? mode,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> lightModeLabel,
    required Arg<Preset<String>> darkModeLabel,
    required Arg<Preset<String>> systemModeLabel,
    required Arg<Preset<String>> tooltip,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.modeArg = $initArg(
         'mode',
         mode,
         EnumArg<ThemeMode>(ThemeMode.light, values: ThemeMode.values),
       )!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.lightModeLabelArg = $initArg(
         'lightModeLabel',
         lightModeLabel,
         null,
       )!,
       this.darkModeLabelArg = $initArg('darkModeLabel', darkModeLabel, null)!,
       this.systemModeLabelArg = $initArg(
         'systemModeLabel',
         systemModeLabel,
         null,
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

  ThemeToggleButtonKnobsArgs.fixed({
    ThemeMode mode = ThemeMode.light,
    required Preset<String> semanticLabel,
    required Preset<String> lightModeLabel,
    required Preset<String> darkModeLabel,
    required Preset<String> systemModeLabel,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
  }) : this.modeArg = $initArg('mode', Arg.fixed(mode), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.lightModeLabelArg = $initArg(
         'lightModeLabel',
         Arg.fixed(lightModeLabel),
         null,
       )!,
       this.darkModeLabelArg = $initArg(
         'darkModeLabel',
         Arg.fixed(darkModeLabel),
         null,
       )!,
       this.systemModeLabelArg = $initArg(
         'systemModeLabel',
         Arg.fixed(systemModeLabel),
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

  final Arg<ThemeMode> modeArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> lightModeLabelArg;

  final Arg<Preset<String>> darkModeLabelArg;

  final Arg<Preset<String>> systemModeLabelArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  ThemeMode get mode => modeArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get lightModeLabel => lightModeLabelArg.value;

  Preset<String> get darkModeLabel => darkModeLabelArg.value;

  Preset<String> get systemModeLabel => systemModeLabelArg.value;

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
    modeArg,
    semanticLabelArg,
    lightModeLabelArg,
    darkModeLabelArg,
    systemModeLabelArg,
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
