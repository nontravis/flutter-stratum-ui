// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'right_checkbox.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumRightCheckbox, StoryArgs<StratumRightCheckbox>>;
typedef _Scenario = StratumRightCheckboxScenario;
typedef _Defaults = StratumRightCheckboxDefaults;
typedef _Story = StratumRightCheckboxStory;
typedef _Args = RightCheckboxKnobsArgs;
final StratumRightCheckboxComponent =
    Component<StratumRightCheckbox, StoryArgs<StratumRightCheckbox>>(
      name: componentMeta.name ?? 'StratumRightCheckbox',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person tick one option, label first and box at the row end, with
room for a short description and an error message.

Draws the Figma RightCheckbox: the [label] with an optional [helperText] and
[errorText] under it, then a [StratumCheckbox], at the three sizes of the
checkbox. Without [showSplit] the whole row is one target: a tap anywhere on
it, Enter, or Space calls [onChanged] through one [StratumInkWell], which
brings one Tab stop and the focus ring around the row. The row fills the
width its parent gives, wraps its text at any text scale, and keeps the box
on the first label line. A non-null [errorText] draws the box in its
negative look and the line with a warning glyph. With [showSplit] the row is
two targets on either side of its divider instead: the box side calls
[onChanged], and the content side (label and helper) calls
[onContentPressed], each with its own Tab stop, hover and press look, and
screen reader node.

## Use when

- A settings panel or preference list leads with labels and lines up its
  controls at the row end

## Don't use when

- The option sits in a standard form read box first; use
  [StratumLeftCheckbox] instead
- The row names the option elsewhere, as in a table cell; use
  [StratumCheckbox] instead

## Accessibility

- Reads [label] as the name of its one node, with checked, unchecked, or
  mixed, and enabled or not; [helperText] then [errorText] read after it
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true
- With [showSplit], reads the box side as above and the content side as a
  button named by [label]; each side also reads [helperText] then
  [errorText]; [disabled] blocks both sides, and a null [onChanged] blocks
  the box side only
- Wraps its text at any text scale and keeps the drawn box size
- Honors reduced motion by showing the end look of a change at once''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRightCheckboxScenario =
    Scenario<StratumRightCheckbox, RightCheckboxKnobsArgs>;
typedef StratumRightCheckboxDefaults =
    Defaults<StratumRightCheckbox, RightCheckboxKnobsArgs>;

class StratumRightCheckboxStory
    extends Story<StratumRightCheckbox, RightCheckboxKnobsArgs> {
  StratumRightCheckboxStory({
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

class RightCheckboxKnobsArgs extends StoryArgs<StratumRightCheckbox> {
  RightCheckboxKnobsArgs({
    Arg<bool?>? value,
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
    required Arg<Preset<StratumCheckboxCustomStyle>> customStyle,
  }) : this.valueArg = $initArg('value', value, NullableBoolArg(false))!,
       this.labelArg = $initArg(
         'label',
         label,
         StringArg('Select Invoice 42'),
       )!,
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
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  RightCheckboxKnobsArgs.fixed({
    bool? value = false,
    String label = 'Select Invoice 42',
    required Preset<String> helperText,
    required Preset<String> errorText,
    bool showSplit = false,
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumCheckboxCustomStyle> customStyle,
  }) : this.valueArg = $initArg(
         'value',
         value == null ? null : Arg.fixed(value),
         null,
       ),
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
       )!;

  final Arg<bool?>? valueArg;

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

  final Arg<Preset<StratumCheckboxCustomStyle>> customStyleArg;

  bool? get value => valueArg?.value;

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

  Preset<StratumCheckboxCustomStyle> get customStyle => customStyleArg.value;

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
  ];
}
