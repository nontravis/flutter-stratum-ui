// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'text_accordion.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<TextAccordionPage, StoryArgs<TextAccordionPage>>;
typedef _Scenario = TextAccordionPageScenario;
typedef _Defaults = TextAccordionPageDefaults;
typedef _Story = TextAccordionPageStory;
typedef _Args = TextAccordionKnobsArgs;
final TextAccordionPageComponent =
    Component<TextAccordionPage, StoryArgs<TextAccordionPage>>(
      name: componentMeta.name ?? 'TextAccordionPage',
      path: componentMeta.path ?? 'disclosure',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Shows or hides a string under one header, such as the answer to a
frequently asked question.

The catalog page of `StratumAccordion.text`: it takes the same parameters
and draws that constructor, so the Text accordion has a page of its own
beside the slot Accordion, as the Figma Accordion page holds both sets.

## Use when

- The body is plain text, such as an answer or a short description

## Don't use when

- The body holds widgets of your own; use the Accordion with a body
- The content is a multi-level hierarchy; use a tree view instead

## Accessibility

- Reads the label and the helper texts in full as a button with its open
  or closed state; the icon and the caret are decorative
- Hides a closed body from Tab and the screen reader
- Wraps its texts and grows the header at a larger text scale''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef TextAccordionPageScenario =
    Scenario<TextAccordionPage, TextAccordionKnobsArgs>;
typedef TextAccordionPageDefaults =
    Defaults<TextAccordionPage, TextAccordionKnobsArgs>;

class TextAccordionPageStory
    extends Story<TextAccordionPage, TextAccordionKnobsArgs> {
  TextAccordionPageStory({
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

class TextAccordionKnobsArgs extends StoryArgs<TextAccordionPage> {
  TextAccordionKnobsArgs({
    required Arg<RequiredPreset<String>> label,
    required Arg<RequiredPreset<String>> content,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> helperEndText,
    required Arg<Preset<Widget>> icon,
    Arg<StratumAccordionCaretSide>? caretSide,
    required Arg<Preset<bool>> expanded,
    Arg<bool>? initiallyExpanded,
    required Arg<Preset<String>> expandedLabel,
    required Arg<Preset<String>> collapsedLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<WindowSize?>? windowSize,
    Arg<StratumAccordionStyle?>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumAccordionCustomStyle>> customStyle,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.contentArg = $initArg('content', content, null)!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.helperEndTextArg = $initArg('helperEndText', helperEndText, null)!,
       this.iconArg = $initArg('icon', icon, null)!,
       this.caretSideArg = $initArg(
         'caretSide',
         caretSide,
         EnumArg<StratumAccordionCaretSide>(
           StratumAccordionCaretSide.start,
           values: StratumAccordionCaretSide.values,
         ),
       )!,
       this.expandedArg = $initArg('expanded', expanded, null)!,
       this.initiallyExpandedArg = $initArg(
         'initiallyExpanded',
         initiallyExpanded,
         BoolArg(false),
       )!,
       this.expandedLabelArg = $initArg('expandedLabel', expandedLabel, null)!,
       this.collapsedLabelArg = $initArg(
         'collapsedLabel',
         collapsedLabel,
         null,
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         NullableEnumArg<StratumAccordionStyle>(
           null,
           values: StratumAccordionStyle.values,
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
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  TextAccordionKnobsArgs.fixed({
    required RequiredPreset<String> label,
    required RequiredPreset<String> content,
    required Preset<String> helperText,
    required Preset<String> helperEndText,
    required Preset<Widget> icon,
    StratumAccordionCaretSide caretSide = StratumAccordionCaretSide.start,
    required Preset<bool> expanded,
    bool initiallyExpanded = false,
    required Preset<String> expandedLabel,
    required Preset<String> collapsedLabel,
    required Preset<String> loadingLabel,
    WindowSize? windowSize = null,
    StratumAccordionStyle? style = null,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumAccordionCustomStyle> customStyle,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.contentArg = $initArg('content', Arg.fixed(content), null)!,
       this.helperTextArg = $initArg(
         'helperText',
         Arg.fixed(helperText),
         null,
       )!,
       this.helperEndTextArg = $initArg(
         'helperEndText',
         Arg.fixed(helperEndText),
         null,
       )!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.caretSideArg = $initArg('caretSide', Arg.fixed(caretSide), null)!,
       this.expandedArg = $initArg('expanded', Arg.fixed(expanded), null)!,
       this.initiallyExpandedArg = $initArg(
         'initiallyExpanded',
         Arg.fixed(initiallyExpanded),
         null,
       )!,
       this.expandedLabelArg = $initArg(
         'expandedLabel',
         Arg.fixed(expandedLabel),
         null,
       )!,
       this.collapsedLabelArg = $initArg(
         'collapsedLabel',
         Arg.fixed(collapsedLabel),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
       this.styleArg = $initArg(
         'style',
         style == null ? null : Arg.fixed(style),
         null,
       ),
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
       )!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<RequiredPreset<String>> contentArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> helperEndTextArg;

  final Arg<Preset<Widget>> iconArg;

  final Arg<StratumAccordionCaretSide> caretSideArg;

  final Arg<Preset<bool>> expandedArg;

  final Arg<bool> initiallyExpandedArg;

  final Arg<Preset<String>> expandedLabelArg;

  final Arg<Preset<String>> collapsedLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<StratumAccordionStyle?>? styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumAccordionCustomStyle>> customStyleArg;

  RequiredPreset<String> get label => labelArg.value;

  RequiredPreset<String> get content => contentArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get helperEndText => helperEndTextArg.value;

  Preset<Widget> get icon => iconArg.value;

  StratumAccordionCaretSide get caretSide => caretSideArg.value;

  Preset<bool> get expanded => expandedArg.value;

  bool get initiallyExpanded => initiallyExpandedArg.value;

  Preset<String> get expandedLabel => expandedLabelArg.value;

  Preset<String> get collapsedLabel => collapsedLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  StratumAccordionStyle? get style => styleArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumAccordionCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    contentArg,
    helperTextArg,
    helperEndTextArg,
    iconArg,
    caretSideArg,
    expandedArg,
    initiallyExpandedArg,
    expandedLabelArg,
    collapsedLabelArg,
    loadingLabelArg,
    windowSizeArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
  ];
}
