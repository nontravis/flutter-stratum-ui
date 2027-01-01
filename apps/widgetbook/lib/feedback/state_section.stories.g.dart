// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'state_section.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumStateSection, StoryArgs<StratumStateSection>>;
typedef _Scenario = StratumStateSectionScenario;
typedef _Defaults = StratumStateSectionDefaults;
typedef _Story = StratumStateSectionStory;
typedef _Args = StateSectionKnobsArgs;
final StratumStateSectionComponent =
    Component<StratumStateSection, StoryArgs<StratumStateSection>>(
      name: componentMeta.name ?? 'StratumStateSection',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A state that fills a page or a main area: a graphic, a headline, and body
copy.

The graphic is the caller's [illustration] or an icon, by [type]. The
graphic is decorative: the title carries the message for a screen reader.

## Use when

- A page or main area has no results, failed to load, or has no content
  before first use

## Don't use when

- The state sits in a small panel, list, sidebar, or modal; use
  [StratumEmptyStateSection] instead
- Content is still loading; use [StratumListSkeleton] instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumStateSectionScenario =
    Scenario<StratumStateSection, StateSectionKnobsArgs>;
typedef StratumStateSectionDefaults =
    Defaults<StratumStateSection, StateSectionKnobsArgs>;

class StratumStateSectionStory
    extends Story<StratumStateSection, StateSectionKnobsArgs> {
  StratumStateSectionStory({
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

class StateSectionKnobsArgs extends StoryArgs<StratumStateSection> {
  StateSectionKnobsArgs({
    required Arg<RequiredPreset<String>> title,
    required Arg<RequiredPreset<String>> description,
    required Arg<Preset<Widget>> illustration,
    required Arg<Preset<Widget>> icon,
    Arg<bool>? center,
    Arg<StratumStateSectionAccent>? accent,
    Arg<StratumStateKind>? stateKind,
    required Arg<Preset<Color>> stateIconColor,
    Arg<SlotPreset>? brandMark,
    required Arg<Preset<StratumStateActions>> actions,
    Arg<StratumStateSectionType>? type,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumStateSectionCustomStyle>> customStyle,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.illustrationArg = $initArg('illustration', illustration, null)!,
       this.iconArg = $initArg('icon', icon, null)!,
       this.centerArg = $initArg('center', center, BoolArg(true))!,
       this.accentArg = $initArg(
         'accent',
         accent,
         EnumArg<StratumStateSectionAccent>(
           StratumStateSectionAccent.strong,
           values: StratumStateSectionAccent.values,
         ),
       )!,
       this.stateKindArg = $initArg(
         'stateKind',
         stateKind,
         EnumArg<StratumStateKind>(
           StratumStateKind.positive,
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
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<StratumStateSectionType>(
           StratumStateSectionType.illustration,
           values: StratumStateSectionType.values,
         ),
       )!,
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

  StateSectionKnobsArgs.fixed({
    required RequiredPreset<String> title,
    required RequiredPreset<String> description,
    required Preset<Widget> illustration,
    required Preset<Widget> icon,
    bool center = true,
    StratumStateSectionAccent accent = StratumStateSectionAccent.strong,
    StratumStateKind stateKind = StratumStateKind.positive,
    required Preset<Color> stateIconColor,
    SlotPreset brandMark = SlotPreset.none,
    required Preset<StratumStateActions> actions,
    StratumStateSectionType type = StratumStateSectionType.illustration,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    ThemeMode? themeMode = null,
    required Preset<StratumStateSectionCustomStyle> customStyle,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.illustrationArg = $initArg(
         'illustration',
         Arg.fixed(illustration),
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
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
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

  final Arg<Preset<Widget>> illustrationArg;

  final Arg<Preset<Widget>> iconArg;

  final Arg<bool> centerArg;

  final Arg<StratumStateSectionAccent> accentArg;

  final Arg<StratumStateKind> stateKindArg;

  final Arg<Preset<Color>> stateIconColorArg;

  final Arg<SlotPreset> brandMarkArg;

  final Arg<Preset<StratumStateActions>> actionsArg;

  final Arg<StratumStateSectionType> typeArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumStateSectionCustomStyle>> customStyleArg;

  RequiredPreset<String> get title => titleArg.value;

  RequiredPreset<String> get description => descriptionArg.value;

  Preset<Widget> get illustration => illustrationArg.value;

  Preset<Widget> get icon => iconArg.value;

  bool get center => centerArg.value;

  StratumStateSectionAccent get accent => accentArg.value;

  StratumStateKind get stateKind => stateKindArg.value;

  Preset<Color> get stateIconColor => stateIconColorArg.value;

  SlotPreset get brandMark => brandMarkArg.value;

  Preset<StratumStateActions> get actions => actionsArg.value;

  StratumStateSectionType get type => typeArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumStateSectionCustomStyle> get customStyle =>
      customStyleArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    illustrationArg,
    iconArg,
    centerArg,
    accentArg,
    stateKindArg,
    stateIconColorArg,
    brandMarkArg,
    actionsArg,
    typeArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    themeModeArg,
    customStyleArg,
  ];
}
