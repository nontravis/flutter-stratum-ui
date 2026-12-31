// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'empty_state_section.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumEmptyStateSection, StoryArgs<StratumEmptyStateSection>>;
typedef _Scenario = StratumEmptyStateSectionScenario;
typedef _Defaults = StratumEmptyStateSectionDefaults;
typedef _Story = StratumEmptyStateSectionStory;
typedef _Args = EmptyStateSectionKnobsArgs;
final StratumEmptyStateSectionComponent =
    Component<StratumEmptyStateSection, StoryArgs<StratumEmptyStateSection>>(
      name: componentMeta.name ?? 'StratumEmptyStateSection',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A compact empty state for a panel, list, sidebar, or modal body that has
nothing to show yet.

It draws an icon, not an illustration, so it fits a small container. The
icon is decorative: the title carries the message for a screen reader.

## Use when

- A list, panel, or sidebar has no items yet, such as an empty inbox

## Don't use when

- The empty, error, or success state fills a page or a main section
- Content is still loading; use [StratumListSkeleton] instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumEmptyStateSectionScenario =
    Scenario<StratumEmptyStateSection, EmptyStateSectionKnobsArgs>;
typedef StratumEmptyStateSectionDefaults =
    Defaults<StratumEmptyStateSection, EmptyStateSectionKnobsArgs>;

class StratumEmptyStateSectionStory
    extends Story<StratumEmptyStateSection, EmptyStateSectionKnobsArgs> {
  StratumEmptyStateSectionStory({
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

class EmptyStateSectionKnobsArgs extends StoryArgs<StratumEmptyStateSection> {
  EmptyStateSectionKnobsArgs({
    required Arg<RequiredPreset<String>> title,
    required Arg<RequiredPreset<String>> description,
    required Arg<Preset<Widget>> icon,
    Arg<bool>? center,
    Arg<StratumEmptyStateSectionAccent>? accent,
    Arg<StratumStateKind>? stateKind,
    required Arg<Preset<Color>> stateIconColor,
    Arg<SlotPreset>? brandMark,
    required Arg<Preset<StratumStateActions>> actions,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumEmptyStateSectionCustomStyle>> customStyle,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.iconArg = $initArg('icon', icon, null)!,
       this.centerArg = $initArg('center', center, BoolArg(true))!,
       this.accentArg = $initArg(
         'accent',
         accent,
         EnumArg<StratumEmptyStateSectionAccent>(
           StratumEmptyStateSectionAccent.strong,
           values: StratumEmptyStateSectionAccent.values,
         ),
       )!,
       this.stateKindArg = $initArg(
         'stateKind',
         stateKind,
         EnumArg<StratumStateKind>(
           StratumStateKind.brand,
           values: StratumStateKind.values,
         ),
       )!,
       this.stateIconColorArg = $initArg(
         'stateIconColor',
         stateIconColor,
         null,
       )!,
       this.brandMarkArg = $initArg(
         'brandMark',
         brandMark,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.actionsArg = $initArg('actions', actions, null)!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  EmptyStateSectionKnobsArgs.fixed({
    required RequiredPreset<String> title,
    required RequiredPreset<String> description,
    required Preset<Widget> icon,
    bool center = true,
    StratumEmptyStateSectionAccent accent =
        StratumEmptyStateSectionAccent.strong,
    StratumStateKind stateKind = StratumStateKind.brand,
    required Preset<Color> stateIconColor,
    SlotPreset brandMark = SlotPreset.none,
    required Preset<StratumStateActions> actions,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    ThemeMode? themeMode = null,
    required Preset<StratumEmptyStateSectionCustomStyle> customStyle,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.centerArg = $initArg('center', Arg.fixed(center), null)!,
       this.accentArg = $initArg('accent', Arg.fixed(accent), null)!,
       this.stateKindArg = $initArg('stateKind', Arg.fixed(stateKind), null)!,
       this.stateIconColorArg = $initArg(
         'stateIconColor',
         Arg.fixed(stateIconColor),
         null,
       )!,
       this.brandMarkArg = $initArg('brandMark', Arg.fixed(brandMark), null)!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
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

  final Arg<RequiredPreset<String>> titleArg;

  final Arg<RequiredPreset<String>> descriptionArg;

  final Arg<Preset<Widget>> iconArg;

  final Arg<bool> centerArg;

  final Arg<StratumEmptyStateSectionAccent> accentArg;

  final Arg<StratumStateKind> stateKindArg;

  final Arg<Preset<Color>> stateIconColorArg;

  final Arg<SlotPreset> brandMarkArg;

  final Arg<Preset<StratumStateActions>> actionsArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumEmptyStateSectionCustomStyle>> customStyleArg;

  RequiredPreset<String> get title => titleArg.value;

  RequiredPreset<String> get description => descriptionArg.value;

  Preset<Widget> get icon => iconArg.value;

  bool get center => centerArg.value;

  StratumEmptyStateSectionAccent get accent => accentArg.value;

  StratumStateKind get stateKind => stateKindArg.value;

  Preset<Color> get stateIconColor => stateIconColorArg.value;

  SlotPreset get brandMark => brandMarkArg.value;

  Preset<StratumStateActions> get actions => actionsArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumEmptyStateSectionCustomStyle> get customStyle =>
      customStyleArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    iconArg,
    centerArg,
    accentArg,
    stateKindArg,
    stateIconColorArg,
    brandMarkArg,
    actionsArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    themeModeArg,
    customStyleArg,
  ];
}
