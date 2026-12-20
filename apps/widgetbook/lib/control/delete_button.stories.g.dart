// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'delete_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumDeleteButton, StoryArgs<StratumDeleteButton>>;
typedef _Scenario = StratumDeleteButtonScenario;
typedef _Defaults = StratumDeleteButtonDefaults;
typedef _Story = StratumDeleteButtonStory;
typedef _Args = DeleteButtonKnobsArgs;
final StratumDeleteButtonComponent =
    Component<StratumDeleteButton, StoryArgs<StratumDeleteButton>>(
      name: componentMeta.name ?? 'StratumDeleteButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Deletes the one item it sits beside, such as a list row, an uploaded file,
or a saved card. Deleting removes data; it never only hides a surface.

Draws the Figma DeleteButton: a trash can or a cross in an IconButton
box, medium unless `size` says otherwise, in one of four
[StratumButtonStyle]s. The glyph is pale at rest and turns negative while
hovered or pressed, over the destructive hover or press fill and its bevel,
whatever the style. A boxed style draws an 8 px space on the leading side,
and on the trailing side when asked; the `ghost` style draws none. A tap,
Enter, or Space runs [onPressed].

The button moves no focus and announces nothing: the screen that removes
the item moves focus to the next item, or to its list after the last one,
and announces the removal.

## Use when

- A table row, file list, or card needs a compact delete action next to
  the item it removes

## Don't use when

- The press only exits or hides a surface; use [StratumCloseButton]
  instead
- The user clears a filter or selection shown as a badge or tag; use
  the close control of that badge or tag instead
- Deleting is the main action of a screen or dialog; use [StratumButton]
  instead

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states; name the item it deletes, such
  as "Delete comment", since no text shows
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled; [tooltip] replaces the text, and an
  empty one shows none
- Keeps its drawn size at any text scale, since it holds no text
- Binds no key but Enter and Space; follow the delete with an Undo or a
  confirmation when the item cannot be recreated easily
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumDeleteButtonScenario =
    Scenario<StratumDeleteButton, DeleteButtonKnobsArgs>;
typedef StratumDeleteButtonDefaults =
    Defaults<StratumDeleteButton, DeleteButtonKnobsArgs>;

class StratumDeleteButtonStory
    extends Story<StratumDeleteButton, DeleteButtonKnobsArgs> {
  StratumDeleteButtonStory({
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

class DeleteButtonKnobsArgs extends StoryArgs<StratumDeleteButton> {
  DeleteButtonKnobsArgs({
    Arg<String>? semanticLabel,
    Arg<bool>? showLeadingSpace,
    Arg<bool>? showTrailingSpace,
    required Arg<Preset<String>> tooltip,
    Arg<StratumButtonStyle>? style,
    Arg<StratumDeleteButtonType>? type,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Delete comment'),
       )!,
       this.showLeadingSpaceArg = $initArg(
         'showLeadingSpace',
         showLeadingSpace,
         BoolArg(true),
       )!,
       this.showTrailingSpaceArg = $initArg(
         'showTrailingSpace',
         showTrailingSpace,
         BoolArg(false),
       )!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumButtonStyle>(
           StratumButtonStyle.ghost,
           values: StratumButtonStyle.values,
         ),
       )!,
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<StratumDeleteButtonType>(
           StratumDeleteButtonType.trash,
           values: StratumDeleteButtonType.values,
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
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  DeleteButtonKnobsArgs.fixed({
    String semanticLabel = 'Delete comment',
    bool showLeadingSpace = true,
    bool showTrailingSpace = false,
    required Preset<String> tooltip,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    StratumDeleteButtonType type = StratumDeleteButtonType.trash,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.showLeadingSpaceArg = $initArg(
         'showLeadingSpace',
         Arg.fixed(showLeadingSpace),
         null,
       )!,
       this.showTrailingSpaceArg = $initArg(
         'showTrailingSpace',
         Arg.fixed(showTrailingSpace),
         null,
       )!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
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

  final Arg<String> semanticLabelArg;

  final Arg<bool> showLeadingSpaceArg;

  final Arg<bool> showTrailingSpaceArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<StratumDeleteButtonType> typeArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  String get semanticLabel => semanticLabelArg.value;

  bool get showLeadingSpace => showLeadingSpaceArg.value;

  bool get showTrailingSpace => showTrailingSpaceArg.value;

  Preset<String> get tooltip => tooltipArg.value;

  StratumButtonStyle get style => styleArg.value;

  StratumDeleteButtonType get type => typeArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    showLeadingSpaceArg,
    showTrailingSpaceArg,
    tooltipArg,
    styleArg,
    typeArg,
    sizeArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
