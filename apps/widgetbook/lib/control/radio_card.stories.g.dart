// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'radio_card.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumRadioCard, StoryArgs<StratumRadioCard>>;
typedef _Scenario<T> = StratumRadioCardScenario<T>;
typedef _Defaults = StratumRadioCardDefaults;
typedef _Story<T> = StratumRadioCardStory<T>;
typedef _Args<T> = RadioCardKnobsArgs<T>;
final StratumRadioCardComponent =
    Component<StratumRadioCard, StoryArgs<StratumRadioCard>>(
      name: componentMeta.name ?? 'StratumRadioCard',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person pick one of a few options, each shown as a card with its own
icon, title, and description, for comparing what the options include.

Draws the Figma RadioCard: a bordered box holding the optional [icon], the
[label] with an optional [helperText] and [errorText] under it, and a
[StratumRadio] at the end. It holds no selection of its own: like the radio,
it reads the group value and reports a pick through the [StratumRadioGroup]
or Flutter [RadioGroup] of the same value type above it. Without [showSplit]
the whole card is one target: a tap anywhere on it, Enter, or Space reports
[value] to the group through one [StratumInkWell], which brings one focus
stop and the focus ring around the card. A selected card draws a thicker
border. The card fills the width its parent gives and wraps its text at any
text scale. A non-null [errorText] draws the radio, and a selected card's
border, in the negative look, and the line with a warning glyph. With
[showSplit] the card is two targets on either side of its divider instead:
the radio side reports the pick, and the content side (icon, label, and
helper) calls [onContentPressed], each with its own focus stop, hover and
press look, and screen reader node.

## Use when

- Two to six exclusive options, such as plans or products, need equal
  weight and a short description each

## Don't use when

- A label alone is enough, or there are more than six to eight options; use
  [StratumLeftRadio] instead
- Space is tight and a compact grid fits better; use [StratumRadioTile]
  instead

## Accessibility

- Reads [label] as the name of its one node, with selected or not in a
  mutually exclusive group, and enabled or not; [helperText] then
  [errorText] read after it
- Tab enters the group on the selected card, else the first enabled one;
  the arrow keys move the selection to the next or previous enabled card,
  wrapping at the ends; Space selects the focused card
- Reads as not enabled and takes no input and no Tab stop while [disabled]
  is true
- With [showSplit], reads the radio side as above and the content side as a
  button named by [label]; [disabled] blocks both sides. Tab also stops on
  the content side of every card, even where it skips an unselected radio
  side, and an arrow key on a content side picks nothing
- Wraps its text at any text scale and keeps the drawn radio size
- Honors reduced motion by showing the end look of a change at once
- A negative [feedbackState] alone changes only color; give the reason in
  words nearby, such as the group's error text
  ([StratumRadioGroup.groupErrorText]).''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRadioCardScenario<T> =
    Scenario<StratumRadioCard<T>, RadioCardKnobsArgs<T>>;
typedef StratumRadioCardDefaults =
    Defaults<StratumRadioCard, RadioCardKnobsArgs>;

class StratumRadioCardStory<T>
    extends Story<StratumRadioCard<T>, RadioCardKnobsArgs<T>> {
  StratumRadioCardStory({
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

class RadioCardKnobsArgs<T> extends StoryArgs<StratumRadioCard<T>> {
  RadioCardKnobsArgs({
    Arg<String>? value,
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
    required Arg<Preset<StratumRadioCustomStyle>> customStyle,
    Arg<bool>? selected,
  }) : this.valueArg = $initArg('value', value, StringArg('starter'))!,
       this.labelArg = $initArg('label', label, StringArg('Starter plan'))!,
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
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.selectedArg = $initArg('selected', selected, BoolArg(false))!;

  RadioCardKnobsArgs.fixed({
    String value = 'starter',
    String label = 'Starter plan',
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
    required Preset<StratumRadioCustomStyle> customStyle,
    bool selected = false,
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
       )!,
       this.selectedArg = $initArg('selected', Arg.fixed(selected), null)!;

  final Arg<String> valueArg;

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

  final Arg<Preset<StratumRadioCustomStyle>> customStyleArg;

  final Arg<bool> selectedArg;

  String get value => valueArg.value;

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

  Preset<StratumRadioCustomStyle> get customStyle => customStyleArg.value;

  bool get selected => selectedArg.value;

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
    selectedArg,
  ];
}
