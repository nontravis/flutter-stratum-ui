// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'right_radio.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumRightRadio, StoryArgs<StratumRightRadio>>;
typedef _Scenario<T> = StratumRightRadioScenario<T>;
typedef _Defaults = StratumRightRadioDefaults;
typedef _Story<T> = StratumRightRadioStory<T>;
typedef _Args<T> = RightRadioKnobsArgs<T>;
final StratumRightRadioComponent =
    Component<StratumRightRadio, StoryArgs<StratumRightRadio>>(
      name: componentMeta.name ?? 'StratumRightRadio',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person pick one option of a single-choice question, label first and
circle at the row end, with room for a short description and an error
message.

Draws the Figma RightRadio: the [label] with an optional [helperText] and
[errorText] under it, then a [StratumRadio], at the three sizes of the
radio. It holds no selection of its own: like the radio, it reads the group
value and reports a pick through the [StratumRadioGroup] or Flutter
[RadioGroup] of the same value type above it. Without [showSplit] the whole
row is one target: a tap anywhere on it, Enter, or Space reports [value] to
the group through one [StratumInkWell], which brings one focus stop and the
focus ring around the row. The row fills the width its parent gives, wraps
its text at any text scale, and keeps the circle on the first label line. A
non-null [errorText] draws the circle in its negative look and the line with
a warning glyph. With [showSplit] the row is two targets on either side of
its divider instead: the circle side reports the pick, and the content side
(label and helper) calls [onContentPressed], each with its own Tab stop,
hover and press look, and screen reader node.

## Use when

- A settings panel or preference list leads with labels and lines up its
  circles at the row end; stack the rows inside one [StratumRadioGroup] for
  one question

## Don't use when

- The option sits in a standard form read circle first; use
  [StratumLeftRadio] instead
- The row names the option elsewhere, as in a table cell; use
  [StratumRadio] instead

## Accessibility

- Reads [label] as the name of its one node, with selected or not in a
  mutually exclusive group, and enabled or not; [helperText] then
  [errorText] read after it
- Tab enters the group on the selected row, else the first enabled one;
  the arrow keys move the selection to the next or previous enabled row,
  wrapping at the ends; Space selects the focused row
- Reads as not enabled and takes no input and no Tab stop while [disabled]
  is true
- With [showSplit], reads the circle side as above and the content side as a
  button named by [label]; each side also reads [helperText] then
  [errorText]; [disabled] blocks both sides. Tab also stops on the content
  side, and the arrow keys act on the circle sides only
- Wraps its text at any text scale and keeps the drawn circle size
- Honors reduced motion by showing the end look of a change at once''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRightRadioScenario<T> =
    Scenario<StratumRightRadio<T>, RightRadioKnobsArgs<T>>;
typedef StratumRightRadioDefaults =
    Defaults<StratumRightRadio, RightRadioKnobsArgs>;

class StratumRightRadioStory<T>
    extends Story<StratumRightRadio<T>, RightRadioKnobsArgs<T>> {
  StratumRightRadioStory({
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

class RightRadioKnobsArgs<T> extends StoryArgs<StratumRightRadio<T>> {
  RightRadioKnobsArgs({
    Arg<String>? value,
    Arg<String>? label,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    Arg<bool>? showSplit,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumRadioCustomStyle>> customStyle,
    Arg<bool>? selected,
  }) : this.valueArg = $initArg('value', value, StringArg('express'))!,
       this.labelArg = $initArg('label', label, StringArg('Express shipping'))!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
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

  RightRadioKnobsArgs.fixed({
    String value = 'express',
    String label = 'Express shipping',
    required Preset<String> helperText,
    required Preset<String> errorText,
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
