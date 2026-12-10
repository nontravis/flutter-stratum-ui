// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'right_toggle.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumRightToggle, StoryArgs<StratumRightToggle>>;
typedef _Scenario = StratumRightToggleScenario;
typedef _Defaults = StratumRightToggleDefaults;
typedef _Story = StratumRightToggleStory;
typedef _Args = RightToggleKnobsArgs;
final StratumRightToggleComponent =
    Component<StratumRightToggle, StoryArgs<StratumRightToggle>>(
      name: componentMeta.name ?? 'StratumRightToggle',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person turn one named setting on or off, label first and switch at
the row end, with room for a short description and an error message.

Draws the Figma RightToggle: the [label] with an optional [helperText] and
[errorText] under it, then a [StratumToggle], at the three sizes of the
toggle. Without [showSplit] the whole row is one target: a tap anywhere on
it, Enter, or Space calls [onChanged] through one [StratumInkWell], which
brings one Tab stop and the focus ring around the row. A horizontal drag
that starts on the track moves the knob as on the bare toggle. The row fills
the width its parent gives, wraps its text at any text scale, and keeps the
track on the first label line. A non-null [errorText] draws the track in its
negative look and the line with a warning glyph. While [loading] it draws
the spinner arc in place of the knob and refuses activation. With
[showSplit] the row is two targets on either side of its divider instead:
the track side calls [onChanged], and the content side (label and helper)
calls [onContentPressed], each with its own Tab stop, hover and press look,
and screen reader node.

## Use when

- A settings panel or preference list leads with labels and lines up its
  switches at the row end

## Don't use when

- The setting sits in a standard form read switch first; use
  [StratumLeftToggle] instead
- A heading or table column already names the setting; use
  [StratumToggle] instead

## Accessibility

- Reads [label] as the name of its one node, as a switch that is on or off,
  and enabled or not; [helperText] then [errorText] read after it
- Reads [loadingLabel] as its value while [loading], else [mixedLabel] while
  [value] is null; each takes the built-in "Saving" or "Partly on" in
  English or Thai when null
- Reads as not enabled and takes no input and no Tab stop while
  [onChanged] is null or [disabled] is true; a loading row keeps its Tab
  stop and ignores Enter and Space
- Offers a tap on the row, Enter, or Space as the alternative to the knob
  drag
- With [showSplit], reads the track side as above and the content side as a
  button named by [label]; each side also reads [helperText] then
  [errorText]; [disabled] blocks both sides, and a null [onChanged] or
  [loading] blocks the track side only
- Wraps its text at any text scale and keeps the drawn track size
- Honors reduced motion by showing the end look of a change at once''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRightToggleScenario =
    Scenario<StratumRightToggle, RightToggleKnobsArgs>;
typedef StratumRightToggleDefaults =
    Defaults<StratumRightToggle, RightToggleKnobsArgs>;

class StratumRightToggleStory
    extends Story<StratumRightToggle, RightToggleKnobsArgs> {
  StratumRightToggleStory({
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

class RightToggleKnobsArgs extends StoryArgs<StratumRightToggle> {
  RightToggleKnobsArgs({
    Arg<bool?>? value,
    Arg<String>? label,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    Arg<bool>? showSplit,
    required Arg<Preset<String>> mixedLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<FeedbackState?>? feedbackState,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumToggleCustomStyle>> customStyle,
  }) : this.valueArg = $initArg('value', value, NullableBoolArg(false))!,
       this.labelArg = $initArg('label', label, StringArg('Dark mode'))!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.showSplitArg = $initArg('showSplit', showSplit, BoolArg(false))!,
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

  RightToggleKnobsArgs.fixed({
    bool? value = false,
    String label = 'Dark mode',
    required Preset<String> helperText,
    required Preset<String> errorText,
    bool showSplit = false,
    required Preset<String> mixedLabel,
    required Preset<String> loadingLabel,
    FeedbackState? feedbackState = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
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
       this.helperTextArg = $initArg(
         'helperText',
         Arg.fixed(helperText),
         null,
       )!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.showSplitArg = $initArg('showSplit', Arg.fixed(showSplit), null)!,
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

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<bool> showSplitArg;

  final Arg<Preset<String>> mixedLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumToggleCustomStyle>> customStyleArg;

  bool? get value => valueArg?.value;

  String get label => labelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  bool get showSplit => showSplitArg.value;

  Preset<String> get mixedLabel => mixedLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumToggleCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    labelArg,
    helperTextArg,
    errorTextArg,
    showSplitArg,
    mixedLabelArg,
    loadingLabelArg,
    feedbackStateArg,
    styleArg,
    sizeArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
  ];
}
