// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'caret.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumCaret, StoryArgs<StratumCaret>>;
typedef _Scenario = StratumCaretScenario;
typedef _Defaults = StratumCaretDefaults;
typedef _Story = StratumCaretStory;
typedef _Args = CaretKnobsArgs;
final StratumCaretComponent = Component<StratumCaret, StoryArgs<StratumCaret>>(
  name: componentMeta.name ?? 'StratumCaret',
  path: componentMeta.path ?? 'utility',
  docsBuilder: componentMeta.docsBuilder,
  docComment:
      r'''Shows that a control opens a menu, dropdown, or disclosure when
activated, as in a select or an accordion trigger. To move to another
page or section, use an arrow icon instead. It stays out of the
semantics tree: the parent control announces expanded or collapsed.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumCaretScenario = Scenario<StratumCaret, CaretKnobsArgs>;
typedef StratumCaretDefaults = Defaults<StratumCaret, CaretKnobsArgs>;

class StratumCaretStory extends Story<StratumCaret, CaretKnobsArgs> {
  StratumCaretStory({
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

class CaretKnobsArgs extends StoryArgs<StratumCaret> {
  CaretKnobsArgs({
    Arg<StratumCaretDirection>? direction,
    Arg<Color?>? customColor,
    Arg<StratumCaretGlyph>? style,
    Arg<ColorEnum?>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumCaretStyle>> customStyle,
    required Arg<Preset<StratumCaretMetrics>> metrics,
  }) : this.directionArg = $initArg(
         'direction',
         direction,
         EnumArg<StratumCaretDirection>(
           StratumCaretDirection.down,
           values: StratumCaretDirection.values,
         ),
       )!,
       this.customColorArg = $initArg(
         'customColor',
         customColor,
         NullableColorArg(null),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumCaretGlyph>(
           StratumCaretGlyph.regular,
           values: StratumCaretGlyph.values,
         ),
       )!,
       this.colorArg = $initArg(
         'color',
         color,
         NullableEnumArg<ColorEnum>(null, values: ColorEnum.values),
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

  CaretKnobsArgs.fixed({
    StratumCaretDirection direction = StratumCaretDirection.down,
    Color? customColor = null,
    StratumCaretGlyph style = StratumCaretGlyph.regular,
    ColorEnum? color = null,
    WidgetSize? size = null,
    required Preset<double> customSize,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumCaretStyle> customStyle,
    required Preset<StratumCaretMetrics> metrics,
  }) : this.directionArg = $initArg('direction', Arg.fixed(direction), null)!,
       this.customColorArg = $initArg(
         'customColor',
         customColor == null ? null : Arg.fixed(customColor),
         null,
       ),
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.colorArg = $initArg(
         'color',
         color == null ? null : Arg.fixed(color),
         null,
       ),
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

  final Arg<StratumCaretDirection> directionArg;

  final Arg<Color?>? customColorArg;

  final Arg<StratumCaretGlyph> styleArg;

  final Arg<ColorEnum?>? colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumCaretStyle>> customStyleArg;

  final Arg<Preset<StratumCaretMetrics>> metricsArg;

  StratumCaretDirection get direction => directionArg.value;

  Color? get customColor => customColorArg?.value;

  StratumCaretGlyph get style => styleArg.value;

  ColorEnum? get color => colorArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumCaretStyle> get customStyle => customStyleArg.value;

  Preset<StratumCaretMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    directionArg,
    customColorArg,
    styleArg,
    colorArg,
    sizeArg,
    customSizeArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
