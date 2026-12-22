// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'tile_toggle.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTileToggle, StoryArgs<StratumTileToggle>>;
typedef _Scenario = StratumTileToggleScenario;
typedef _Defaults = StratumTileToggleDefaults;
typedef _Story = StratumTileToggleStory;
typedef _Args = TileToggleKnobsArgs;
final StratumTileToggleComponent =
    Component<StratumTileToggle, StoryArgs<StratumTileToggle>>(
      name: componentMeta.name ?? 'StratumTileToggle',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person turn one setting on or off, shown as a compact tile that a
short label alone identifies, for a grid of settings of equal weight.

Draws the Figma TileToggle: a bordered tile with a [StratumToggle] over the
optional [icon] and the [label], centered. The track stays in view whether
the tile is on or off, and the label reads muted while the tile is off. The
whole tile is one target: a tap anywhere on it, Enter, or Space calls
[onChanged] through one [StratumInkWell], which brings one Tab stop and the
focus ring around the tile. A horizontal drag that starts on the track moves
the knob as on the bare toggle. The tile is square: 96 px per side as Figma
draws it, or [customSize] when set, and it never stretches to its parent's
width. It grows taller only when its label cannot fit, so no text clips. A
[StratumToggleGroup] lays its tiles side by side and wraps them to the next
line when a line is full. It keeps its plain border when on and draws the
thicker negative border while [feedbackState] is negative. A tile draws no
helper or error line. While [loading] it draws the spinner arc in place of
the knob and refuses activation.

## Use when

- Four or more settings must fit a tight grid and each label explains
  itself

## Don't use when

- A setting needs an icon or description to be understood; use
  [StratumCardToggle] instead
- Settings stack in a single column; use [StratumLeftToggle] or
  [StratumRightToggle] instead

## Accessibility

- Reads [label] as the name of its one node, as a switch that is on or off,
  and enabled or not; the icon reads nothing
- Reads [loadingLabel] as its value while [loading], else [mixedLabel] while
  [value] is null; each takes the built-in "Saving" or "Partly on" in
  English or Thai when null
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true; a loading tile keeps its Tab
  stop and ignores Enter and Space
- Offers a tap on the tile, Enter, or Space as the alternative to the knob
  drag
- Wraps its label at any text scale and keeps the drawn track size
- Honors reduced motion by showing the end look of a change at once
- A negative [feedbackState] alone changes only color; give the reason in
  words nearby, such as the group's error text
  ([StratumToggleGroup.groupErrorText]).''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTileToggleScenario =
    Scenario<StratumTileToggle, TileToggleKnobsArgs>;
typedef StratumTileToggleDefaults =
    Defaults<StratumTileToggle, TileToggleKnobsArgs>;

class StratumTileToggleStory
    extends Story<StratumTileToggle, TileToggleKnobsArgs> {
  StratumTileToggleStory({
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

class TileToggleKnobsArgs extends StoryArgs<StratumTileToggle> {
  TileToggleKnobsArgs({
    Arg<bool?>? value,
    Arg<String>? label,
    Arg<SlotPreset>? icon,
    required Arg<Preset<String>> mixedLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumToggleCustomStyle>> customStyle,
  }) : this.valueArg = $initArg('value', value, NullableBoolArg(false))!,
       this.labelArg = $initArg('label', label, StringArg('Wi-Fi'))!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.icon, values: SlotPreset.values),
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
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  TileToggleKnobsArgs.fixed({
    bool? value = false,
    String label = 'Wi-Fi',
    SlotPreset icon = SlotPreset.icon,
    required Preset<String> mixedLabel,
    required Preset<String> loadingLabel,
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumToggleCustomStyle> customStyle,
  }) : this.valueArg = $initArg(
         'value',
         value == null ? null : Arg.fixed(value),
         null,
       ),
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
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
       )!;

  final Arg<bool?>? valueArg;

  final Arg<String> labelArg;

  final Arg<SlotPreset> iconArg;

  final Arg<Preset<String>> mixedLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumToggleCustomStyle>> customStyleArg;

  bool? get value => valueArg?.value;

  String get label => labelArg.value;

  SlotPreset get icon => iconArg.value;

  Preset<String> get mixedLabel => mixedLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumToggleCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    labelArg,
    iconArg,
    mixedLabelArg,
    loadingLabelArg,
    feedbackStateArg,
    styleArg,
    sizeArg,
    customSizeArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
  ];
}
