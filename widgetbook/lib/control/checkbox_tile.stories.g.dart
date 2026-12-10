// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'checkbox_tile.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCheckboxTile, StoryArgs<StratumCheckboxTile>>;
typedef _Scenario = StratumCheckboxTileScenario;
typedef _Defaults = StratumCheckboxTileDefaults;
typedef _Story = StratumCheckboxTileStory;
typedef _Args = CheckboxTileKnobsArgs;
final StratumCheckboxTileComponent =
    Component<StratumCheckboxTile, StoryArgs<StratumCheckboxTile>>(
      name: componentMeta.name ?? 'StratumCheckboxTile',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person tick several short options laid out side by side in a grid,
each recognized at a glance.

Draws the Figma CheckboxTile: a bordered tile with the optional [icon] over
the [label], centered. A ticked tile draws a thicker border and a
[StratumCheckbox] badge in its top end corner; an unticked one shows no
badge. The whole tile is one target: a tap anywhere on it, Enter, or Space
calls [onChanged] through one [StratumInkWell], which brings one Tab stop
and the focus ring around the tile. The tile is square: 96 px per side as
Figma draws it, or [customSize] when set, and it never stretches to its
parent's width. It grows taller only when its label cannot fit, so no text
clips. A [StratumCheckboxGroup] lays its tiles side by side and wraps them
to the next line when a line is full. A tile draws no helper or error line;
a negative [feedbackState] draws its negative border.

## Use when

- Features, tags, or categories sit in a grid and each needs only a label
  and an optional icon

## Don't use when

- Each option needs a description to be understood; use
  [StratumCheckboxCard] instead
- The options read as a vertical list; use [StratumLeftCheckbox] instead

## Accessibility

- Reads [label] as the name of its one node, with checked or unchecked, and
  enabled or not, whether or not the badge shows
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true
- Wraps its label at any text scale and keeps the drawn badge size
- Honors reduced motion by showing the end look of a change at once
- A negative [feedbackState] alone changes only color; give the reason in
  words nearby, such as the group's error text
  ([StratumCheckboxGroup.groupErrorText]).''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCheckboxTileScenario =
    Scenario<StratumCheckboxTile, CheckboxTileKnobsArgs>;
typedef StratumCheckboxTileDefaults =
    Defaults<StratumCheckboxTile, CheckboxTileKnobsArgs>;

class StratumCheckboxTileStory
    extends Story<StratumCheckboxTile, CheckboxTileKnobsArgs> {
  StratumCheckboxTileStory({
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

class CheckboxTileKnobsArgs extends StoryArgs<StratumCheckboxTile> {
  CheckboxTileKnobsArgs({
    Arg<bool>? value,
    Arg<String>? label,
    Arg<SlotPreset>? icon,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumCheckboxCustomStyle>> customStyle,
  }) : this.valueArg = $initArg('value', value, BoolArg(false))!,
       this.labelArg = $initArg('label', label, StringArg('Wi-Fi'))!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.icon, values: SlotPreset.values),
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
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  CheckboxTileKnobsArgs.fixed({
    bool value = false,
    String label = 'Wi-Fi',
    SlotPreset icon = SlotPreset.icon,
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumCheckboxCustomStyle> customStyle,
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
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
       )!;

  final Arg<bool> valueArg;

  final Arg<String> labelArg;

  final Arg<SlotPreset> iconArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumCheckboxCustomStyle>> customStyleArg;

  bool get value => valueArg.value;

  String get label => labelArg.value;

  SlotPreset get icon => iconArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumCheckboxCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    labelArg,
    iconArg,
    feedbackStateArg,
    styleArg,
    sizeArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
  ];
}
