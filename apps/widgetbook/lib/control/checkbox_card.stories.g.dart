// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'checkbox_card.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCheckboxCard, StoryArgs<StratumCheckboxCard>>;
typedef _Scenario = StratumCheckboxCardScenario;
typedef _Defaults = StratumCheckboxCardDefaults;
typedef _Story = StratumCheckboxCardStory;
typedef _Args = CheckboxCardKnobsArgs;
final StratumCheckboxCardComponent =
    Component<StratumCheckboxCard, StoryArgs<StratumCheckboxCard>>(
      name: componentMeta.name ?? 'StratumCheckboxCard',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person tick one of a few options, each shown as a card with its own
icon, title, and description, for comparing what the options include.

Draws the Figma CheckboxCard: a bordered box holding the optional [icon],
the [label] with an optional [helperText] and [errorText] under it, and a
[StratumCheckbox] at the end. Without [showSplit] the whole card is one
target: a tap anywhere on it, Enter, or Space calls [onChanged] through one
[StratumInkWell], which brings one Tab stop and the focus ring around the
card. A selected card draws a thicker border. The card fills the width its
parent gives and wraps its text at any text scale. A non-null [errorText]
draws the checkbox, and a selected card's border, in the negative look, and
the line with a warning glyph. With [showSplit] the card is two targets on
either side of its divider instead: the checkbox side calls [onChanged], and
the content side (icon, label, and helper) calls [onContentPressed], each
with its own Tab stop, hover and press look, and screen reader node.

## Use when

- Two to six options, such as plans or add-ons, need equal weight and a
  short description each

## Don't use when

- A label alone is enough, or there are more than six to eight options; use
  [StratumLeftCheckbox] instead
- Space is tight and a compact grid fits better; use [StratumCheckboxTile]
  instead

## Accessibility

- Reads [label] as the name of its one node, with checked or unchecked, and
  enabled or not; [helperText] then [errorText] read after it
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true
- With [showSplit], reads the checkbox side as above and the content side
  as a button named by [label]; [disabled] blocks both sides, and a null
  [onChanged] blocks the checkbox side only
- Wraps its text at any text scale and keeps the drawn checkbox size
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
typedef StratumCheckboxCardScenario =
    Scenario<StratumCheckboxCard, CheckboxCardKnobsArgs>;
typedef StratumCheckboxCardDefaults =
    Defaults<StratumCheckboxCard, CheckboxCardKnobsArgs>;

class StratumCheckboxCardStory
    extends Story<StratumCheckboxCard, CheckboxCardKnobsArgs> {
  StratumCheckboxCardStory({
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

class CheckboxCardKnobsArgs extends StoryArgs<StratumCheckboxCard> {
  CheckboxCardKnobsArgs({
    Arg<bool>? value,
    Arg<String>? label,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    Arg<SlotPreset>? icon,
    Arg<bool>? showSplit,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumCheckboxCustomStyle>> customStyle,
  }) : this.valueArg = $initArg('value', value, BoolArg(false))!,
       this.labelArg = $initArg('label', label, StringArg('Priority support'))!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.icon, values: SlotPreset.values),
       )!,
       this.showSplitArg = $initArg('showSplit', showSplit, BoolArg(false))!,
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

  CheckboxCardKnobsArgs.fixed({
    bool value = false,
    String label = 'Priority support',
    required Preset<String> helperText,
    required Preset<String> errorText,
    SlotPreset icon = SlotPreset.icon,
    bool showSplit = false,
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumCheckboxCustomStyle> customStyle,
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.helperTextArg = $initArg(
         'helperText',
         Arg.fixed(helperText),
         null,
       )!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.showSplitArg = $initArg('showSplit', Arg.fixed(showSplit), null)!,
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

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<SlotPreset> iconArg;

  final Arg<bool> showSplitArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumCheckboxCustomStyle>> customStyleArg;

  bool get value => valueArg.value;

  String get label => labelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  SlotPreset get icon => iconArg.value;

  bool get showSplit => showSplitArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumCheckboxCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    labelArg,
    helperTextArg,
    errorTextArg,
    iconArg,
    showSplitArg,
    feedbackStateArg,
    styleArg,
    sizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
  ];
}
