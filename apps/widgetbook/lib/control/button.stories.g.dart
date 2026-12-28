// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumButton, StoryArgs<StratumButton>>;
typedef _Scenario = StratumButtonScenario;
typedef _Defaults = StratumButtonDefaults;
typedef _Story = StratumButtonStory;
typedef _Args = ButtonKnobsArgs;
final StratumButtonComponent =
    Component<StratumButton, StoryArgs<StratumButton>>(
      name: componentMeta.name ?? 'StratumButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Performs one action named by a short text label, with an optional icon
before or after it, a badge count, and a keyboard shortcut hint.

Draws the Figma Button: one of six [StratumButtonStyle]s at the five sizes
[StratumButtonMetrics] holds. The extra tiny size draws the small step, and
the extra huge size the huge one. The button is as wide as its content
in a parent that gives no tight width, and fills a tight width with its
content centered. A [label] that does not fit, or a larger text scale,
wraps onto more lines and grows the button taller; it is never cut with an
ellipsis. A [customWidth] sets the box width, and a [customHeight] sets
its least height with the label and icon of the largest step that fits,
each over the size step. A hovered button draws its style's hover fill and
the inner bevel of the theme's hover shadow level that its Figma frame
binds. A tap, Enter, or Space runs [onPressed] through the tap surface of
[StratumInkWell], which brings the focus ring, the hover and press overlay
where the style paints no fill of its own, and a target grown to the
platform minimum around the drawn size. The tiny size is its own target, at
least 24 px each way.

## Use when

- An action has a clear, nameable outcome, such as "Save", "Continue", or
  "Delete", and the label states what will happen

## Don't use when

- One recognizable glyph names the action; use [StratumIconButton] instead
- The action needs an icon above a short label, as in a tab bar or an
  action grid; use [StratumVerticalButton] instead
- One main action has related alternatives in a menu beside it; use
  [StratumSplitButton] instead

## Accessibility

- Reads [semanticLabel] when set, else [label], as the name of its one
  button node, followed by [badgeText] and, after a comma, the key names
  of [shortcut] while its caps show, with its enabled, disabled, and
  focused states; add the object to the name when one label repeats on a
  screen, such as "Edit address"
- Hides the label, icons, badge, and shortcut caps from the screen reader
  so the name is read once; the button binds no key of [shortcut]
- While [loading], keeps its size, focus, and Tab stop but runs nothing on
  a tap, Enter, or Space; reads the name, then [loadingLabel] or the
  built-in loading label, or the percent once [progress] shows
- Scales the label with the text size and wraps it; the button grows taller
- Honors reduced motion by jumping the hover and press change and stopping
  the spinner on a still frame''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumButtonScenario = Scenario<StratumButton, ButtonKnobsArgs>;
typedef StratumButtonDefaults = Defaults<StratumButton, ButtonKnobsArgs>;

class StratumButtonStory extends Story<StratumButton, ButtonKnobsArgs> {
  StratumButtonStory({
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

class ButtonKnobsArgs extends StoryArgs<StratumButton> {
  ButtonKnobsArgs({
    Arg<String>? label,
    Arg<String?>? semanticLabel,
    required Arg<Preset<IconData>> leadingIcon,
    required Arg<Preset<IconData>> trailingIcon,
    required Arg<Preset<String>> badgeText,
    required Arg<Preset<IconData>> badgeIcon,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    required Arg<Preset<String>> loadingLabel,
    Arg<double?>? progress,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumButtonMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    required Arg<Preset<StratumProgressBarMetrics>> progressBarMetrics,
  }) : this.labelArg = $initArg('label', label, StringArg('Save changes'))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.leadingIconArg = $initArg('leadingIcon', leadingIcon, null)!,
       this.trailingIconArg = $initArg('trailingIcon', trailingIcon, null)!,
       this.badgeTextArg = $initArg('badgeText', badgeText, null)!,
       this.badgeIconArg = $initArg('badgeIcon', badgeIcon, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.progressArg = $initArg(
         'progress',
         progress,
         NullableDoubleArg(null),
       )!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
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

  ButtonKnobsArgs.fixed({
    String label = 'Save changes',
    String? semanticLabel = null,
    required Preset<IconData> leadingIcon,
    required Preset<IconData> trailingIcon,
    required Preset<String> badgeText,
    required Preset<IconData> badgeIcon,
    required Preset<StratumKeyboardShortcut> shortcut,
    required Preset<String> loadingLabel,
    double? progress = null,
    StratumButtonStyle style = StratumButtonStyle.filledBrand,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumButtonCustomStyle> customStyle,
    required Preset<StratumButtonMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    required Preset<StratumProgressBarMetrics> progressBarMetrics,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel == null ? null : Arg.fixed(semanticLabel),
         null,
       ),
       this.leadingIconArg = $initArg(
         'leadingIcon',
         Arg.fixed(leadingIcon),
         null,
       )!,
       this.trailingIconArg = $initArg(
         'trailingIcon',
         Arg.fixed(trailingIcon),
         null,
       )!,
       this.badgeTextArg = $initArg('badgeText', Arg.fixed(badgeText), null)!,
       this.badgeIconArg = $initArg('badgeIcon', Arg.fixed(badgeIcon), null)!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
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
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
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

  final Arg<String> labelArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<Preset<IconData>> leadingIconArg;

  final Arg<Preset<IconData>> trailingIconArg;

  final Arg<Preset<String>> badgeTextArg;

  final Arg<Preset<IconData>> badgeIconArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<double?>? progressArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumButtonMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<Preset<StratumProgressBarMetrics>> progressBarMetricsArg;

  String get label => labelArg.value;

  String? get semanticLabel => semanticLabelArg?.value;

  Preset<IconData> get leadingIcon => leadingIconArg.value;

  Preset<IconData> get trailingIcon => trailingIconArg.value;

  Preset<String> get badgeText => badgeTextArg.value;

  Preset<IconData> get badgeIcon => badgeIconArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  double? get progress => progressArg?.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumButtonMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  Preset<StratumProgressBarMetrics> get progressBarMetrics =>
      progressBarMetricsArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    semanticLabelArg,
    leadingIconArg,
    trailingIconArg,
    badgeTextArg,
    badgeIconArg,
    shortcutArg,
    loadingLabelArg,
    progressArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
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
