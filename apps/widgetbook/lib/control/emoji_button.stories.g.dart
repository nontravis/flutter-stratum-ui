// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'emoji_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumEmojiButton, StoryArgs<StratumEmojiButton>>;
typedef _Scenario = StratumEmojiButtonScenario;
typedef _Defaults = StratumEmojiButtonDefaults;
typedef _Story = StratumEmojiButtonStory;
typedef _Args = EmojiButtonKnobsArgs;
final StratumEmojiButtonComponent =
    Component<StratumEmojiButton, StoryArgs<StratumEmojiButton>>(
      name: componentMeta.name ?? 'StratumEmojiButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Performs one action shown by a single emoji, such as a reaction, where the
emoji carries the meaning a glyph would.

Draws the Figma EmojiButton: the caller's [emoji] centered in the box of
an IconButton at small, medium, or large, in the `ghost`, `outline`, or
`shaded` style, with the hover, press, busy, and disabled looks of
[StratumIconButton]. The emoji draws at the glyph side of its step and does
not grow with the text scale. A tap, Enter, or Space runs [onPressed].

## Use when

- One emoji is the whole action, as in a reaction row under a post or a
  message

## Don't use when

- The action is a standard glyph such as edit or share; use
  [StratumIconButton] instead
- The action needs a text label; use [StratumButton] instead

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states; name the reaction, such as
  "React with thumbs up", since the emoji is hidden from a screen reader
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled or [loading]; [tooltip] replaces
  the text, and an empty one shows none
- Keeps its drawn size and the emoji's side at any text scale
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
typedef StratumEmojiButtonScenario =
    Scenario<StratumEmojiButton, EmojiButtonKnobsArgs>;
typedef StratumEmojiButtonDefaults =
    Defaults<StratumEmojiButton, EmojiButtonKnobsArgs>;

class StratumEmojiButtonStory
    extends Story<StratumEmojiButton, EmojiButtonKnobsArgs> {
  StratumEmojiButtonStory({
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

class EmojiButtonKnobsArgs extends StoryArgs<StratumEmojiButton> {
  EmojiButtonKnobsArgs({
    Arg<String>? emoji,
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
  }) : this.emojiArg = $initArg('emoji', emoji, StringArg('👍'))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('React with thumbs up'),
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
           StratumButtonStyle.outline,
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

  EmojiButtonKnobsArgs.fixed({
    String emoji = '👍',
    String semanticLabel = 'React with thumbs up',
    required Preset<String> loadingLabel,
    double? progress = null,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.outline,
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
  }) : this.emojiArg = $initArg('emoji', Arg.fixed(emoji), null)!,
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

  final Arg<String> emojiArg;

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

  String get emoji => emojiArg.value;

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
    emojiArg,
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
