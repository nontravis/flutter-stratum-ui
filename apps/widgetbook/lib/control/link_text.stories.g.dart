// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'link_text.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumLinkText, StoryArgs<StratumLinkText>>;
typedef _Scenario = StratumLinkTextScenario;
typedef _Defaults = StratumLinkTextDefaults;
typedef _Story = StratumLinkTextStory;
typedef _Args = LinkTextKnobsArgs;
final StratumLinkTextComponent =
    Component<StratumLinkText, StoryArgs<StratumLinkText>>(
      name: componentMeta.name ?? 'StratumLinkText',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Points from running text to a related page or an outside resource, as a
standalone link in the reading flow.

Draws the Figma LinkText: the words in the link color with an underline
that deepens on hover and press, and, when it is external, the outside-link
icon after them. A tap, click, or Enter runs [onPressed]; the package
never opens an address, so the app does. Space does not press it: it
passes to the page, which scrolls where the platform's shortcuts bind
Space to scrolling. The tap target grows to the platform minimum around
the drawn row. A [customHeight] picks the larger of the two sizes whose
line of words fits it; a [customWidth] sets the width the words wrap
inside, never narrower than an external link's icon and its gap, and the
tap target still grows to the platform minimum around it, so the laid-out
box is never smaller than that minimum.

On a `MediaPlate`, the words, icon, and underline take the plate's color;
the underline is whole and doubles in thickness on hover and press.

## Use when

- A sentence or paragraph points to another page or an outside resource,
  such as "terms & conditions" in a consent line
- The link leaves the product; set [isExternal] so the icon and the
  screen reader say so, unless it sits in a feedback surface that marks it

## Don't use when

- The link is the main call to action, or it submits, saves, or deletes;
  use a button instead
- The tap moves between top-level sections of the app; use the
  navigation instead

## Accessibility

- Reads as a link labelled by [text]; an external link adds the built-in
  "opens in a new tab", or [externalLabel], to that label
- Is a Tab stop in reading order while enabled; a disabled link, or one
  with a null [onPressed], is none and reads disabled, drawn in its normal
  look in grayscale at the theme's disabled opacity
- Keeps the link recognizable without color by the underline and the icon
- Keeps the hover and press color fade under reduced motion, since only
  movement is cut and this link moves nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumLinkTextScenario = Scenario<StratumLinkText, LinkTextKnobsArgs>;
typedef StratumLinkTextDefaults = Defaults<StratumLinkText, LinkTextKnobsArgs>;

class StratumLinkTextStory extends Story<StratumLinkText, LinkTextKnobsArgs> {
  StratumLinkTextStory({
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

class LinkTextKnobsArgs extends StoryArgs<StratumLinkText> {
  LinkTextKnobsArgs({
    required Arg<RequiredPreset<String>> text,
    Arg<bool>? isExternal,
    required Arg<Preset<String>> externalLabel,
    required Arg<Preset<String>> semanticLabel,
    Arg<bool>? underlined,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumLinkTextStyle>> customStyle,
    required Arg<Preset<StratumLinkTextMetrics>> metrics,
  }) : this.textArg = $initArg('text', text, null)!,
       this.isExternalArg = $initArg('isExternal', isExternal, BoolArg(false))!,
       this.externalLabelArg = $initArg('externalLabel', externalLabel, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.underlinedArg = $initArg('underlined', underlined, BoolArg(true))!,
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
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  LinkTextKnobsArgs.fixed({
    required RequiredPreset<String> text,
    bool isExternal = false,
    required Preset<String> externalLabel,
    required Preset<String> semanticLabel,
    bool underlined = true,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumLinkTextStyle> customStyle,
    required Preset<StratumLinkTextMetrics> metrics,
  }) : this.textArg = $initArg('text', Arg.fixed(text), null)!,
       this.isExternalArg = $initArg(
         'isExternal',
         Arg.fixed(isExternal),
         null,
       )!,
       this.externalLabelArg = $initArg(
         'externalLabel',
         Arg.fixed(externalLabel),
         null,
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.underlinedArg = $initArg(
         'underlined',
         Arg.fixed(underlined),
         null,
       )!,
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

  final Arg<RequiredPreset<String>> textArg;

  final Arg<bool> isExternalArg;

  final Arg<Preset<String>> externalLabelArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<bool> underlinedArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumLinkTextStyle>> customStyleArg;

  final Arg<Preset<StratumLinkTextMetrics>> metricsArg;

  RequiredPreset<String> get text => textArg.value;

  bool get isExternal => isExternalArg.value;

  Preset<String> get externalLabel => externalLabelArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  bool get underlined => underlinedArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumLinkTextStyle> get customStyle => customStyleArg.value;

  Preset<StratumLinkTextMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    textArg,
    isExternalArg,
    externalLabelArg,
    semanticLabelArg,
    underlinedArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
