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
    Arg<StratumCaretGlyph>? style,
    Arg<StratumCaretDirection>? direction,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<ColorEnum?>? color,
    Arg<Color?>? customColor,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? disabled,
    required Arg<Preset<StratumCaretStyle>> customStyle,
    required Arg<Preset<StratumCaretMetrics>> metrics,
  }) : this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumCaretGlyph>(
           StratumCaretGlyph.regular,
           values: StratumCaretGlyph.values,
         ),
       )!,
       this.directionArg = $initArg(
         'direction',
         direction,
         EnumArg<StratumCaretDirection>(
           StratumCaretDirection.down,
           values: StratumCaretDirection.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.colorArg = $initArg(
         'color',
         color,
         NullableEnumArg<ColorEnum>(null, values: ColorEnum.values),
       )!,
       this.customColorArg = $initArg(
         'customColor',
         customColor,
         NullableColorArg(null),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  CaretKnobsArgs.fixed({
    StratumCaretGlyph style = StratumCaretGlyph.regular,
    StratumCaretDirection direction = StratumCaretDirection.down,
    WidgetSize? size = null,
    required Preset<double> customSize,
    ColorEnum? color = null,
    Color? customColor = null,
    ThemeMode? themeMode = null,
    bool disabled = false,
    required Preset<StratumCaretStyle> customStyle,
    required Preset<StratumCaretMetrics> metrics,
  }) : this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.directionArg = $initArg('direction', Arg.fixed(direction), null)!,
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
       this.colorArg = $initArg(
         'color',
         color == null ? null : Arg.fixed(color),
         null,
       ),
       this.customColorArg = $initArg(
         'customColor',
         customColor == null ? null : Arg.fixed(customColor),
         null,
       ),
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<StratumCaretGlyph> styleArg;

  final Arg<StratumCaretDirection> directionArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<ColorEnum?>? colorArg;

  final Arg<Color?>? customColorArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumCaretStyle>> customStyleArg;

  final Arg<Preset<StratumCaretMetrics>> metricsArg;

  StratumCaretGlyph get style => styleArg.value;

  StratumCaretDirection get direction => directionArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  ColorEnum? get color => colorArg?.value;

  Color? get customColor => customColorArg?.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get disabled => disabledArg.value;

  Preset<StratumCaretStyle> get customStyle => customStyleArg.value;

  Preset<StratumCaretMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    styleArg,
    directionArg,
    sizeArg,
    customSizeArg,
    colorArg,
    customColorArg,
    themeModeArg,
    disabledArg,
    customStyleArg,
    metricsArg,
  ];
}
