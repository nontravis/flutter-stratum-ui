// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'accordion.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumAccordion, StoryArgs<StratumAccordion>>;
typedef _Scenario = StratumAccordionScenario;
typedef _Defaults = StratumAccordionDefaults;
typedef _Story = StratumAccordionStory;
typedef _Args = AccordionKnobsArgs;
final StratumAccordionComponent =
    Component<StratumAccordion, StoryArgs<StratumAccordion>>(
      name: componentMeta.name ?? 'StratumAccordion',
      path: componentMeta.path ?? 'disclosure',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Shows or hides a body of any content under one header, such as the
advanced settings of a form.

Also called: Collapsible, Expansion panel, Disclosure.
[StratumAccordion.text] takes a string instead of a widget and draws it as
the section's text.

Fills the width its parent gives. [style] picks one of three Figma looks
and [size] one of large, medium, and small, large by default whatever the
theme's default size; any other explicit size fails an assertion. The
header is at least as tall as its size draws, and its label and helper
texts wrap and grow it at a larger text scale. A tap, a click, Enter, or
Space on the header toggles the section. With [expanded] set the caller
owns the state and [onExpansionChanged] reports each request; with it null
the section keeps its own state, starting from [initiallyExpanded], and a
[PageStorageKey] on the section keeps that state through a lazy list. A
[customHeight] picks the largest size that fits and sets the header height,
never below the small header. Inside a [StratumAccordionGroup] the group's
style, size, width, and header height win over the section's own.

## Use when

- Secondary content, such as advanced settings or a filter list, should
  stay closed until asked for

## Don't use when

- The body is plain text only; use [StratumAccordion.text] instead
- The content is a multi-level hierarchy; use a tree view instead

## Accessibility

- Reads the [label] and the helper texts in full; the [icon] and the caret
  are decorative and hidden from the screen reader
- Reads the header as a button with its open or closed state, and the
  spinner of [loading] as a busy announcement
- Hides a closed body from Tab and the screen reader
- Wraps its texts and grows the header at a larger text scale''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumAccordionScenario =
    Scenario<StratumAccordion, AccordionKnobsArgs>;
typedef StratumAccordionDefaults =
    Defaults<StratumAccordion, AccordionKnobsArgs>;

class StratumAccordionStory
    extends Story<StratumAccordion, AccordionKnobsArgs> {
  StratumAccordionStory({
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

class AccordionKnobsArgs extends StoryArgs<StratumAccordion> {
  AccordionKnobsArgs({
    required Arg<RequiredPreset<String>> label,
    required Arg<RequiredPreset<Widget>> body,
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
       this.bodyArg = $initArg('body', body, null)!,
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

  AccordionKnobsArgs.fixed({
    required RequiredPreset<String> label,
    required RequiredPreset<Widget> body,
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
       this.bodyArg = $initArg('body', Arg.fixed(body), null)!,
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

  final Arg<RequiredPreset<Widget>> bodyArg;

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

  RequiredPreset<Widget> get body => bodyArg.value;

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
    bodyArg,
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
