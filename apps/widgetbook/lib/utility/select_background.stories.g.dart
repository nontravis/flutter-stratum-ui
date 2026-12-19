// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'select_background.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSelectBackground, StoryArgs<StratumSelectBackground>>;
typedef _Scenario = StratumSelectBackgroundScenario;
typedef _Defaults = StratumSelectBackgroundDefaults;
typedef _Story = StratumSelectBackgroundStory;
typedef _Args = SelectBackgroundKnobsArgs;
final StratumSelectBackgroundComponent =
    Component<StratumSelectBackground, StoryArgs<StratumSelectBackground>>(
      name: componentMeta.name ?? 'StratumSelectBackground',
      path: componentMeta.path ?? 'utility',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Paints a rounded surface behind [child] while [isSelected] is true and
nothing while false, as the chosen-item look of a row, tile, or segment.

The surface fades in and out over the theme's default motion, and
changes at once under reduced motion. It follows [child]'s size, adds no
Tab stop, binds no key, and marks [child] selected for screen readers
while [isSelected] is true. A fill change alone is color-only meaning:
the holding component adds a second cue, such as a check icon.

[color] takes [ColorEnum.brand] or [ColorEnum.gray]; null is brand, and
any other value fails an assertion in a debug build and draws brand in a
release build. The surface merges [child] into one semantics node, so wrap
one item, not a group of controls. [customStyle] merges over the surface's
look, so every field it sets wins. It forwards no other base parameter: the
holder owns disabled.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSelectBackgroundScenario =
    Scenario<StratumSelectBackground, SelectBackgroundKnobsArgs>;
typedef StratumSelectBackgroundDefaults =
    Defaults<StratumSelectBackground, SelectBackgroundKnobsArgs>;

class StratumSelectBackgroundStory
    extends Story<StratumSelectBackground, SelectBackgroundKnobsArgs> {
  StratumSelectBackgroundStory({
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

class SelectBackgroundKnobsArgs extends StoryArgs<StratumSelectBackground> {
  SelectBackgroundKnobsArgs({
    Arg<bool>? isSelected,
    Arg<SlotPreset>? child,
    Arg<StratumSelectBackgroundStyle>? style,
    required Arg<RequiredPreset<ColorEnum>> color,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.isSelectedArg = $initArg('isSelected', isSelected, BoolArg(true))!,
       this.childArg = $initArg(
         'child',
         child,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumSelectBackgroundStyle>(
           StratumSelectBackgroundStyle.solid,
           values: StratumSelectBackgroundStyle.values,
         ),
       )!,
       this.colorArg = $initArg('color', color, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  SelectBackgroundKnobsArgs.fixed({
    bool isSelected = true,
    SlotPreset child = SlotPreset.slot,
    StratumSelectBackgroundStyle style = StratumSelectBackgroundStyle.solid,
    required RequiredPreset<ColorEnum> color,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
  }) : this.isSelectedArg = $initArg(
         'isSelected',
         Arg.fixed(isSelected),
         null,
       )!,
       this.childArg = $initArg('child', Arg.fixed(child), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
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

  final Arg<bool> isSelectedArg;

  final Arg<SlotPreset> childArg;

  final Arg<StratumSelectBackgroundStyle> styleArg;

  final Arg<RequiredPreset<ColorEnum>> colorArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  bool get isSelected => isSelectedArg.value;

  SlotPreset get child => childArg.value;

  StratumSelectBackgroundStyle get style => styleArg.value;

  RequiredPreset<ColorEnum> get color => colorArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    isSelectedArg,
    childArg,
    styleArg,
    colorArg,
    themeModeArg,
    customStyleArg,
  ];
}
