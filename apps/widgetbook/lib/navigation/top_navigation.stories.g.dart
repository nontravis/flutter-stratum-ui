// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'top_navigation.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumTopNavigation, StoryArgs<StratumTopNavigation>>;
typedef _Scenario = StratumTopNavigationScenario;
typedef _Defaults = StratumTopNavigationDefaults;
typedef _Story = StratumTopNavigationStory;
typedef _Args = TopNavigationKnobsArgs;
final StratumTopNavigationComponent =
    Component<StratumTopNavigation, StoryArgs<StratumTopNavigation>>(
      name: componentMeta.name ?? 'StratumTopNavigation',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The bar across the top of an app or site, holding the brand and the app's
own navigation, such as menus and the account. Also called navbar or app bar.

The bar spans the width of its parent, which must be bounded (inside a
`Row`, wrap it in `Expanded`); a tight parent (`Expanded`,
`Positioned.fill`) gives the box the parent's height, with the bar drawn at
its top. A slot child that forces an infinite height raises a layout error.

## Use when

- Every page needs one consistent top bar with the brand or the app's main
  links

## Don't use when

- The bar names the page and holds Back; use [StratumTitleTopNavigation]
  instead
- A search field takes the place of the title; use
  [StratumSearchTopNavigation] instead
- The main navigation lives in a side panel; use the side navigation instead
- A phone app switches among three to five top-level destinations; use the
  bottom navigation instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTopNavigationScenario =
    Scenario<StratumTopNavigation, TopNavigationKnobsArgs>;
typedef StratumTopNavigationDefaults =
    Defaults<StratumTopNavigation, TopNavigationKnobsArgs>;

class StratumTopNavigationStory
    extends Story<StratumTopNavigation, TopNavigationKnobsArgs> {
  StratumTopNavigationStory({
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

class TopNavigationKnobsArgs extends StoryArgs<StratumTopNavigation> {
  TopNavigationKnobsArgs({
    Arg<SlotPreset>? left,
    Arg<SlotPreset>? center,
    Arg<SlotPreset>? right,
    required Arg<Preset<StratumIconButton>> minimizeButton,
    Arg<StratumTopNavigationAlign>? align,
    Arg<bool>? fullWidth,
    Arg<bool>? primary,
    Arg<WindowSize?>? windowSize,
    Arg<ThemeMode?>? themeMode,
    Arg<SlotPreset>? brand,
  }) : this.leftArg = $initArg(
         'left',
         left,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.centerArg = $initArg(
         'center',
         center,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.rightArg = $initArg(
         'right',
         right,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.minimizeButtonArg = $initArg(
         'minimizeButton',
         minimizeButton,
         null,
       )!,
       this.alignArg = $initArg(
         'align',
         align,
         EnumArg<StratumTopNavigationAlign>(
           StratumTopNavigationAlign.start,
           values: StratumTopNavigationAlign.values,
         ),
       )!,
       this.fullWidthArg = $initArg('fullWidth', fullWidth, BoolArg(false))!,
       this.primaryArg = $initArg('primary', primary, BoolArg(true))!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.brandArg = $initArg(
         'brand',
         brand,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!;

  TopNavigationKnobsArgs.fixed({
    SlotPreset left = SlotPreset.slot,
    SlotPreset center = SlotPreset.slot,
    SlotPreset right = SlotPreset.slot,
    required Preset<StratumIconButton> minimizeButton,
    StratumTopNavigationAlign align = StratumTopNavigationAlign.start,
    bool fullWidth = false,
    bool primary = true,
    WindowSize? windowSize = null,
    ThemeMode? themeMode = null,
    SlotPreset brand = SlotPreset.none,
  }) : this.leftArg = $initArg('left', Arg.fixed(left), null)!,
       this.centerArg = $initArg('center', Arg.fixed(center), null)!,
       this.rightArg = $initArg('right', Arg.fixed(right), null)!,
       this.minimizeButtonArg = $initArg(
         'minimizeButton',
         Arg.fixed(minimizeButton),
         null,
       )!,
       this.alignArg = $initArg('align', Arg.fixed(align), null)!,
       this.fullWidthArg = $initArg('fullWidth', Arg.fixed(fullWidth), null)!,
       this.primaryArg = $initArg('primary', Arg.fixed(primary), null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.brandArg = $initArg('brand', Arg.fixed(brand), null)!;

  final Arg<SlotPreset> leftArg;

  final Arg<SlotPreset> centerArg;

  final Arg<SlotPreset> rightArg;

  final Arg<Preset<StratumIconButton>> minimizeButtonArg;

  final Arg<StratumTopNavigationAlign> alignArg;

  final Arg<bool> fullWidthArg;

  final Arg<bool> primaryArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<SlotPreset> brandArg;

  SlotPreset get left => leftArg.value;

  SlotPreset get center => centerArg.value;

  SlotPreset get right => rightArg.value;

  Preset<StratumIconButton> get minimizeButton => minimizeButtonArg.value;

  StratumTopNavigationAlign get align => alignArg.value;

  bool get fullWidth => fullWidthArg.value;

  bool get primary => primaryArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  SlotPreset get brand => brandArg.value;

  @override
  List<Arg?> get list => [
    leftArg,
    centerArg,
    rightArg,
    minimizeButtonArg,
    alignArg,
    fullWidthArg,
    primaryArg,
    windowSizeArg,
    themeModeArg,
    brandArg,
  ];
}
