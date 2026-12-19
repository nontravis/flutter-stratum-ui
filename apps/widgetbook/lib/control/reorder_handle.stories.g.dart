// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'reorder_handle.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumReorderHandle, StoryArgs<StratumReorderHandle>>;
typedef _Scenario = StratumReorderHandleScenario;
typedef _Defaults = StratumReorderHandleDefaults;
typedef _Story = StratumReorderHandleStory;
typedef _Args = ReorderHandleKnobsArgs;
final StratumReorderHandleComponent =
    Component<StratumReorderHandle, StoryArgs<StratumReorderHandle>>(
      name: componentMeta.name ?? 'StratumReorderHandle',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Moves the [ReorderableListViewLayout] item it sits in: a drag past the
touch slop lifts the item and closes its open menu, and a tap opens a
menu of the item's moves.

Place one in each item the list builds. It reads the item's moves from
the list, so it needs no index and stays right after a move. A pick
moves the item as the list's screen-reader move action does and reports
it through `onReorderItem`; a tap fires no drag callback.

## Accessibility

- Reads as one button inside the item, named [semanticLabel] or the
  built-in reorder label, enabled or disabled
- Enter or Space opens the menu; the menu lists only the moves the item
  can take, named as the list's screen-reader actions, and Esc or a pick
  returns focus to the handle
- Takes only its narrow box in the item, while its tap area grows past
  the box to the platform's minimum tap target; the hover fill and the
  focus ring hug the box
- Shows the grab cursor under a mouse, and the forbidden cursor while
  disabled
- Shows its name as a tooltip on a pointer rest or keyboard focus; a
  touch press-and-hold drags instead
- Reads disabled, opens no menu, and starts no drag while [disabled] or
  while the list holds one item''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumReorderHandleScenario =
    Scenario<StratumReorderHandle, ReorderHandleKnobsArgs>;
typedef StratumReorderHandleDefaults =
    Defaults<StratumReorderHandle, ReorderHandleKnobsArgs>;

class StratumReorderHandleStory
    extends Story<StratumReorderHandle, ReorderHandleKnobsArgs> {
  StratumReorderHandleStory({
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

class ReorderHandleKnobsArgs extends StoryArgs<StratumReorderHandle> {
  ReorderHandleKnobsArgs({
    required Arg<Preset<String>> semanticLabel,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumIconButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumIconButtonMetrics>> metrics,
  }) : this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumButtonStyle>(
           StratumButtonStyle.ghost,
           values: StratumButtonStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  ReorderHandleKnobsArgs.fixed({
    required Preset<String> semanticLabel,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    WidgetSize? size = null,
    required Preset<double> customSize,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumIconButtonCustomStyle> customStyle,
    required Preset<StratumIconButtonMetrics> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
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

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumIconButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconButtonMetrics>> metricsArg;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumIconButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    styleArg,
    sizeArg,
    customSizeArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
